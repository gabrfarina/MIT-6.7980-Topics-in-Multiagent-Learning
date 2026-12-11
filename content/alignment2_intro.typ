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
$ u_A: cal(A) times cal(Y) -> RR $
So do other parties — e.g. AI models, AI providers, etc.
$ u_(B_i): cal(A) times cal(Y) -> RR $

This model assumes that these utility functions exist. It is reasonable to think of humans as having some implicit utility function that we use to evaluate the world. While it certainly must be very complicated and we may be unable to articulate it well, and we certainly don’t perfectly optimize for it, we would be happy if someone else did. The same idea goes for models. At the end of the day, models are giant optimizers, and whatever they are optimizing for can be thought of as a utility function that describes their actions.

The lecture calls Alice and provider $B_i$ aligned if their utilities satisfy
$ u_A(a, y) = alpha u_(B_i)(a, y) + beta(y)
  quad "for some" quad alpha > 0, quad beta: cal(Y) -> RR. $
At a shared belief $p$ over states, the expected difference between any two actions is
$ sum_y p(y) (u_A(a, y) - u_A(a', y))
  = alpha sum_y p(y) (u_(B_i)(a, y) - u_(B_i)(a', y)). $
The state-dependent offset cancels from the comparison, and the positive scale preserves its sign. So Alice and the provider have the same set of optimal actions at any shared belief.

To see why agreement in each known state is weaker, consider two actions $a$ and $b$ and two states $y_1$ and $y_2$. The payoff from $b$ is zero for both agents in either state. The payoffs from $a$ in $(y_1, y_2)$ are $(2, -1)$ for Alice and $(1, -2)$ for the provider. Both prefer $a$ when they know the state is $y_1$ and $b$ when they know it is $y_2$. But if the states are equally likely, Alice's expected payoff from $a$ is $1/2$, while the provider's is $-1/2$. They choose different actions even with the same belief.

Historically, much of the work on AI alignment is centered on aligning the AI (e.g. RLHF). But what if perfect alignment (obtaining the same utility function) is hard? Can we still get aligned behavior from systems comprised of misaligned components? This is the structure which we will study in this lecture and ask for something weaker: the models may be misaligned, but there are a bunch of models that are misaligned with each other in a way that spans the true utility function we care about. It turns out that this assumption gives nice theoretical guarantees on outcomes being good. We will study this structure through two vignettes:

*Emergent alignment from competition*
Models conversational AI models: can converse/inform but cannot directly act
The user takes actions; Ai providers have preferences over user actions
E.g., how they vote, what they buy, etc. But users have a choice over which AIs they use
*Safe delegated authorization*
Agentic systems now take direct actions (think about coding agents) 
The user steps away while the system works - but delegates approval of risky actions to other (potentially misaligned) agents.
When can diverse misalignment guarantee safety relative to a baseline policy
