# Command reference

| Command | PowerShell | CMD | Bash / Zsh / Fish |
|---|---|---|---|
| fetch | Reprint dashboard | Run script again | Reprint dashboard |
| fl | List files | Not provided as persistent command | List files |
| gstatus | Git status | Use git status | Git status |
| glog | Recent commits | Use git log | Recent commits |
| gs | git status | — | git status |
| gl | git log --oneline -10 | — | git log --oneline -10 |
| gp | git pull | — | git pull |
| gpush | git push | — | git push |
| cpu, ram, gpu, disk, net, dev, proc | PowerShell helpers | — | — |

Git commands require Git and a repository in the current directory. The CMD edition is intentionally basic because CMD has limited native system-inspection features. Its initial release is a dashboard script, not a persistent command framework.
