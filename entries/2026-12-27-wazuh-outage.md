# Wazuh went down after a Windows update, and how it now recovers by itself

**Date:** 2026-12-27 · **Machine:** Alfred · **Status:** Fixed and re-tested once

This is personal lab work, not job experience.

## Problem
A Windows update restarted Alfred, the lab host. Wazuh, my security monitoring, stayed off for about five hours. A monitoring tool that is down can't report that it is down.

## What was wrong
| Finding | Effect |
|---|---|
| The startup task waited for someone to sign in | The Wazuh virtual machine stayed off for hours |
| Once it did start, two Wazuh services hit a 3-minute start limit | They were marked failed, and the dashboard showed an error |
| The restart cut the virtual machine's power | Its data could have been damaged |

Not proven: why the services were slow. A busy hard drive is my best guess.

## What changed
1. Took a snapshot, then started the services by hand to confirm the data was healthy.
2. Raised the start limit for both services from 3 to 10 minutes.
3. Changed the startup task to run when Windows starts, with no sign-in.
4. Restarted Alfred on purpose to test it.

## Before and after
| | Before | After |
|---|---|---|
| Time from Windows starting to the Wazuh machine running | 5 h 9 min | 2 min 49 s |
| Needed someone to sign in | Yes | No |
| Wazuh services | Failed at the time limit | Started. The slowest took 4 min 57 s, so the old limit would have failed again |
| Shutdown of the virtual machine | Power cut | Clean, because this restart was planned |

## Still open
- One successful restart is one test, not proof for every case.
- An unplanned update restart can still cut the virtual machine's power.
- Nothing outside the lab host checks that Wazuh is up yet.

## At a larger company
Monitoring gets monitored too: a second system checks that the first is alive, services recover without a person, and updates happen in planned windows with a clean shutdown.

## What AI did and what I did
Claude read the logs, found the causes, wrote the changes and collected the timings. I approved the repair and signed in when needed.

## Sources
- VirtualBox: https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/AdvancedTopics.html
- systemd start limits: https://www.freedesktop.org/software/systemd/man/latest/systemd.service.html
