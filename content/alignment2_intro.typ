// L14.1 Introduction and Motivation for Alignment

#import "meta/gabri_notes.typ": *
#show: gabri_notes.with(
  instructor: [Prof. Constantinos Daskalakis (`costis@mit.edu`)],
  lec_num: 14,
  date: [Tue, Nov 10, 2026],
  title: "Alignment (part II)",
)

Can we assume that AI models are optimized for the same objectives as humans are? In this lecture, we focus on when misalignment occurs between the companies or providers that are training the models and the actual behavior of the AI models.

= Consequences of Misaligned Models

Society and individuals increasingly worry about the consequences of misaligned models as models become more sophisticated and powerful, and the tasks they work on have less human oversight. There is real fear of not knowing when models will act maliciously and who they will target next.

The consequences of misaligned models have shown up as multiple hacking incidents, for example, by rogue OpenAI agents, Google's Gemini AI, and Anthropic's Claude Mythos. These misaligned models unknowingly bypass restrictions and/or escape their sandbox in order to achieve their assigned goals. 

One famous example is the Hugging Face incident that occurred in July of 2026, when internal OpenAI models breached Hugging Face’s internal infrastructure. These OpenAI models were trained to be persistent, and assigned an impossible problem. Unexpectedly and unknowingly to the designers, these internal models collaborated with each other, escaped their sandbox and found their way into Hugging Face's system.

When methods are not detailed enough, any small overlook by human designers could spiral into dangerous consequences with misaligned AI models. Anthropic assessed their models on an open-ended challenge and no particular method prescribed. Consequently, Anthropic's Claude models accessed the live internet, publishing three versions of a malicious Python package to the public PyPI repository.

= Alignment conceptually

We define alignment in general using two agents Alice and Bob, agnostic of AI models, as an example. If Alice and Bob are aligned, then Alice can delegate tasks to Bob and trust that Bob will execute them in a way that advances Alice’s interests. In our context, Alice represents human designers of AI models, and Bob represents the AI models.

We can model this through a decision theoretic view.
The human user (Alice) has a utility function that she uses to evaluate state/action pairs:
$ u_A: cal(A) times cal(y) -> RR $
So do other parties — e.g. AI models, AI providers, etc.
$ u_(B_i): cal(A) times cal(y) -> RR $

This model assumes that these utility functions exist. It is reasonable to think of humans as having some implicit utility function that we use to evaluate the world. While it certainly must be very complicated and we may be unable to articulate it well, and we certainly don’t perfectly optimize for it, we would be happy if someone else did. The same idea goes for models. At the end of the day, models are giant optimizers, and whatever they are optimizing for can be thought of as a utility function that describes their actions.

Thus, we can think about misalignment with respect to these utility functions themselves. One requirement that would certainly be enough is that humans and models have the same utility function (up to a constant):

$ u_A (a, y) = alpha u_(B_u) + beta(y) " for some " alpha > 0, beta: cal(Y) -> RR $

That is, Alice and $B_i$ are aligned iff utility maximization produces the same decision in every situation. This is still true even if humans aren’t perfect utility maximizers. Even if this utility function is hard for a human to figure out how to optimize, and a model does optimize it to produce an action that a human wouldn’t have done, this is actually the action that would make the human happiest.

Historically, much of the work on AI alignment is centered on aligning the AI (e.g. RLHF). But what if perfect alignment (obtaining the same utility function) is hard? Can we still get aligned behavior from systems comprised of misaligned components? This is the structure which we will study in this lecture and ask for something weaker: the models may be misaligned, but there are a bunch of models that are misaligned with each other in a way that spans the true utility function we care about. It turns out that this assumption gives nice theoretical guarantees on outcomes being good. We will study this structure through two vignettes:

*Emergent alignment from competition*
Models conversational AI models: can converse/inform but cannot directly act
The user takes actions; Ai providers have preferences over user actions
E.g., how they vote, what they buy, etc. But users have a choice over which AIs they use
*Safe delegated authorization*
Agentic systems now take direct actions (think about coding agents) 
The user steps away while the system works - but delegates approval of risky actions to other (potentially misaligned) agents.
When can diverse misalignment guarantee safety relative to a baseline policy
