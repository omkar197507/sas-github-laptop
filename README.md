# SAS + GitHub Actions: laptop demo

A demo of the pipeline for DEV, FA, RE and PROD that needs only a browser, Git and a free GitHub account.

- **Not real SAS.** `demo/sas` is a small stand-in that understands only the sample programs here.
- **Not a real server.** The jobs run on GitHub's machines. A cache keeps each "server disk" between runs.
- **Public repository.** Never add company code, data, server names or passwords.

The setup steps are in the guide, section "Try it on your own laptop".

To show a failing test, change `sum(claim_amount)` to `sum(claim_amount)*2` in `sas/macros/claims_summary.sas` on a branch and open a pull request.
