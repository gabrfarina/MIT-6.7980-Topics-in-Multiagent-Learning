"""Bounded, unauthenticated checks of public HTTP(S) links added by a PR."""
from concurrent.futures import ThreadPoolExecutor
from functools import partial
import ipaddress
import socket
import subprocess
from urllib.error import HTTPError, URLError
from urllib.parse import unquote, urlsplit, urlunsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener


def public_url(url):
    parsed=urlsplit(url)
    if parsed.scheme not in ('http','https') or not parsed.hostname or parsed.username or parsed.password or parsed.port not in (None,80,443):
        raise ValueError('Only public HTTP(S) URLs without credentials are checked')
    addresses=socket.getaddrinfo(parsed.hostname,parsed.port or (443 if parsed.scheme=='https' else 80))
    if not addresses or any(not ipaddress.ip_address(item[4][0]).is_global for item in addresses):
        raise ValueError('Private or special-use network destination is not checked')
    return urlunsplit(parsed._replace(fragment=''))


class PublicRedirect(HTTPRedirectHandler):
    def redirect_request(self,req,fp,code,msg,headers,newurl):
        public_url(newurl)
        return super().redirect_request(req,fp,code,msg,headers,newurl)


def repository_file(url, repository):
    """Resolve this repository's published main-branch file links only."""
    parsed=urlsplit(url)
    parts=parsed.path.split('/',5)
    if (parsed.scheme=='https' and parsed.netloc.lower()=='github.com'
            and len(parts)==6 and '/'.join(parts[1:3]).lower()==repository.lower()
            and parts[3:5]==['blob','main']):
        return unquote(parts[5])
    return None


def probe_repository_file(checkout, path):
    # Check the Git tree, not the working directory: build products must not
    # make an unpublished or misspelled source link appear valid. cat-file
    # also avoids following filesystem symlinks outside the snapshot.
    if not path or path.startswith('/') or '..' in path.split('/'):
        return ('error','Invalid repository file path')
    result=subprocess.run(['git','-C',str(checkout),'cat-file','-t','HEAD:'+path],
                          capture_output=True,text=True,timeout=8)
    if result.returncode==0 and result.stdout.strip()=='blob':
        return None
    return ('error','No tracked file at this path in the proposed merge')


def probe(url, *, checkout=None, repository=None):
    try:
        if checkout is not None and repository:
            path=repository_file(url,repository)
            if path is not None:
                return probe_repository_file(checkout,path)
        url=public_url(url)
        opener=build_opener(PublicRedirect())
        for method in ('HEAD','GET'):
            try:
                with opener.open(Request(url,method=method,headers={'User-Agent':'Course-PR-Checks/1.0'}),timeout=8) as response:
                    return None if response.status<400 else ('warning',f'HTTP {response.status}')
            except HTTPError as error:
                status=error.code
                error.close()
                if method=='HEAD':continue
                return ('error' if status in (404,410) else 'warning',f'HTTP {status}')
    except (OSError,ValueError,URLError,subprocess.TimeoutExpired) as error:
        return ('warning',str(error)[:180])


def audit(entries, *, checkout=None, repository=None):
    old={x['url'] for x in entries if x['side']=='before'}
    added=sorted({x['url'] for x in entries if x['side']=='after'}-old)
    findings=[]
    check=partial(probe,checkout=checkout,repository=repository)
    with ThreadPoolExecutor(max_workers=4) as pool:
        for url,result in zip(added[:80],pool.map(check,added[:80])):
            if result:
                level,message=result
                findings.append(dict(side='after',level=level,code='external-link',page='',message=f'{url}: {message}'))
    if len(added)>80:
        findings.append(dict(side='after',level='warning',code='external-link-limit',page='',message=f'Checked 80 of {len(added)} new URLs; remaining URLs require inspection.'))
    return findings,len(added[:80])
