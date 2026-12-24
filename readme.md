# mise bootstrap

A mise bootstrap project providing my dotfiles, and bootstrap profiles for various machines and roles.

All profiles require an age identity for fnox to render secrets.

Can be used for {linux,windows} x {desktop,server}, and/or in conjunction with my other windows bootstrapping projects:

- <https://github.com/chrishenn/unattend>
- <https://github.com/chrishenn/chplib>
- <https://github.com/chrishenn/scoops>
- <https://github.com/chrishenn/drivers>

---

## usage

linux

```bash
# required for bootstrapping secrets
export FNOX_AGE_KEY=<key>

# required becase init.sh calls `mise bootstrap --save-env`
export MISE_ENV=rakuos_set
# aurora desktop profile group (fedora atomic)
export MISE_ENV=aurora_set
# rack4 server profile group (fedora atomic)
export MISE_ENV=rack4_set
# vps0 server profile group (ubuntu)
export MISE_ENV=vps0_set

# use process substitution rather than `curl | bash`, so that mise bootstrap prompts for vars/secrets work on stdout
bash <(curl https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.sh)
```

windows

```pwsh
# required for bootstrapping secrets
$env:FNOX_AGE_KEY = "<key>"

# automatic profile 'windows' active
irm https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.ps1 | iex

# Run with flag `hw_auto` to auto-detect supported hardware types and activate matching mise profiles
# Profiles specified with MISE_ENV are merged with auto-detected profiles in init.ps1
$env:MISE_ENV = 'nvgpu,amdcpu'
iex "& {$(irm https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.ps1)} -hw_auto"
```

---

## todo

- set the default sshd login shell to pwsh?
- add pycharm pkl plugin
- add bootstrap for windows server
- bootstrap windows with 'mise bootstrap remote'
- bootstrap vps0 with root user account, setting up 'chris' user and ssh login

## notes

The only clunky bit is manually setting the miserc environment(s) for the machine. ~/.config/mise/miserc.toml does not
support templating, and the only per-machine setting is the `env = [..]` line, which is slightly irritating.
Update: mise added per-machine ~/.config/mise/miserc.local.toml, as I had originally expected to be present - irritation
above still stands. Afaik there's no programmatic way to write miserc.local.toml built into mise, so the scripts will
have to stay
Update: programmatic way to write miserc.local.toml is now built into mise. yay. `mise bootstrap --save-env` will err if
there are no envs set, so I guess we'll have to manually check for that in the init.sh script - not the worst thing, and
necessary because ~/.config/mise is wiped out by `mise bootstrap --config-dir`. So --save-env plus --config-dir should
give us the correct ordering, and we just need to make sure MISE_ENV is set on running init.sh.

github caches downloads, so check if the server-side cache is expired when you're debugging the script invoke syntax:

```bash
curl https://raw.githubusercontent.com/chrishenn/bootstrap/main/init.sh > tmp.bash
cat tmp.bash
```

mise clones the bootstrap repo with https, setting an https git remote, which cannot accept pushes. To set an ssh url
for pushes: (update: I also did this with an includeif in ~/.gitconfig)

```bash
git remote set-url --push origin git@github.com:chrishenn/bootstrap.git
```

- rakuos
  - origami
    - very promising, but not ready yet
    - xvideo bridge launches silly nonsense window on login
    - overwrites my themes and dotfiles on login - you can't be doing that, buddy
    - window title bars are hit and miss - corrupted on konsole, sometimes missing on pycharm
    - full refresh on my monitors hard-bricks the whole desktop
  - niri
    - pycharm
      - niri desktop/pycharm can't handle changing focus in pycharm properly, esp in the search box, which atm is a bit of a
        deal-breaker.
      - pycharm can't figure out how to sync my settings and extensions, somehow, again ... hoo boy I do NOT like IDEs very much rn ...
    - Bitwarden with its strange browser pop-out is of course, jank
    - Otherwise, I love the niri WM with no bar. Very clean!
  - cosmic
    - All I want is alt+number for a given half-screen pane. Failing that, a clickable icon on the panel.
    - Window+arrow for snap is configurable using system keyboard shortcuts
      - Shortcuts appear to very break pretty fast - very beta
    - window resize handles don't quite work yet
    - no obvious way to turn off animations
    - gui launches, workspace overview from sys panel quite slow/janky
    - text generally laggy, with occasional huge lag spikes - could be a pycharm problem, of course
    - some ideas are there, and the tiling mode is probably worth trying, but otherwise lacks polish/performance
    - I wonder is dolphin will work well
    - not sure how to set default shell for cosmic term

## ref

- <https://github.com/bassemkaroui/.dotfiles-mise>
- <https://github.com/cicorias/mise-bootstrap>
- <https://github.com/jensdev/mise-bootstrap/>
