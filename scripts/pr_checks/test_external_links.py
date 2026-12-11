from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
from urllib.error import HTTPError

from external_links import audit, probe, repository_file


class RepositoryLinkTests(unittest.TestCase):
    repository='example/course'
    prefix='https://github.com/example/course/blob/main/'

    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.checkout=Path(self.tmp.name)
        self.git('init','-q')
        source=self.checkout/'content'/'new note #1.typ'
        source.parent.mkdir()
        source.write_text('= A new lecture\n')
        self.git('add','content')
        self.git('-c','user.name=Test','-c','user.email=test@example.com',
                 '-c','commit.gpgsign=false','commit','-qm','Add source')

    def git(self,*args):
        return subprocess.run(['git','-C',str(self.checkout),*args],
                              capture_output=True,text=True,check=True)

    def check(self,url):
        return probe(url,checkout=self.checkout,repository=self.repository)

    def test_added_source_is_checked_in_git_without_requesting_main(self):
        # On the live default branch this new source would still return 404.
        with patch('external_links.build_opener') as remote:
            self.assertIsNone(self.check(self.prefix+'content/new%20note%20%231.typ#L1'))
        remote.assert_not_called()

    def test_missing_untracked_and_directory_targets_still_fail(self):
        (self.checkout/'content/generated.typ').write_text('not committed')
        for path in ('content/missing.typ','content/generated.typ','content'):
            with self.subTest(path=path),patch('external_links.build_opener') as remote:
                level,message=self.check(self.prefix+path)
                self.assertEqual(level,'error')
                self.assertIn('No tracked file',message)
                remote.assert_not_called()

    def test_invalid_paths_cannot_escape_the_repository(self):
        for path in ('','%2Fetc/passwd','content/%2E%2E/secret'):
            with self.subTest(path=path):
                self.assertEqual(self.check(self.prefix+path),
                                 ('error','Invalid repository file path'))

    def test_other_repositories_and_refs_are_still_checked_over_http(self):
        urls=[
            'https://github.com/other/course/blob/main/content/new.typ',
            'https://github.com/example/course/blob/topic/content/new.typ',
            'https://github.com/example/course/blob/'+'a'*40+'/content/new.typ',
            'https://example.org/reference',
        ]
        for url in urls:
            with self.subTest(url=url),patch('external_links.public_url',return_value=url),\
                    patch('external_links.build_opener') as remote:
                remote.return_value.open.side_effect=HTTPError(url,404,'Not Found',{},None)
                self.assertEqual(self.check(url),('error','HTTP 404'))
                self.assertEqual(remote.return_value.open.call_count,2)

    def test_credentials_alternate_hosts_and_non_main_refs_do_not_match(self):
        for url in (
            'https://user@github.com/example/course/blob/main/content/a.typ',
            'https://github.com.evil.example/example/course/blob/main/content/a.typ',
            'http://github.com/example/course/blob/main/content/a.typ',
            'https://github.com/example/course/blob/Main/content/a.typ',
        ):
            with self.subTest(url=url):
                self.assertIsNone(repository_file(url,self.repository))

    def test_without_snapshot_context_the_http_check_is_unchanged(self):
        url=self.prefix+'content/new%20note%20%231.typ'
        with patch('external_links.public_url',return_value=url),\
                patch('external_links.build_opener') as remote:
            remote.return_value.open.side_effect=HTTPError(url,404,'Not Found',{},None)
            self.assertEqual(probe(url),('error','HTTP 404'))

    def test_audit_passes_snapshot_context_and_reports_real_missing_file(self):
        valid=self.prefix+'content/new%20note%20%231.typ'
        missing=self.prefix+'content/missing.typ'
        existing='https://example.org/existing'
        entries=[dict(side='before',url=existing),dict(side='after',url=existing),
                 dict(side='after',url=valid),dict(side='after',url=valid),
                 dict(side='after',url=missing)]
        with patch('external_links.build_opener') as remote:
            findings,count=audit(entries,checkout=self.checkout,repository=self.repository)
        self.assertEqual(count,2)
        self.assertEqual(len(findings),1)
        self.assertEqual(findings[0]['level'],'error')
        self.assertIn(missing,findings[0]['message'])
        remote.assert_not_called()

    def test_audit_keeps_the_network_limit(self):
        entries=[dict(side='after',url=f'https://example.org/{i}') for i in range(81)]
        with patch('external_links.probe',return_value=None) as check:
            findings,count=audit(entries)
        self.assertEqual(count,80)
        self.assertEqual(check.call_count,80)
        self.assertEqual([x['code'] for x in findings],['external-link-limit'])


if __name__=='__main__':unittest.main()
