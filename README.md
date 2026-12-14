## mullvadd selinux

SELinux module for mullvad-daemon. Its purpose is to limit rootful daemon only to the necessary SELinux types, retaining all its (almost) functionality. Only fedora-based distributions are supported.

Has been tested with static `/etc/resolv.conf` (i.e. without `systemd-resolved`). Most likely, he will be able to work safely with `systemd-resolved`, because `/run/systemd/resolve/stub-resolv.conf` has a permitted type

In addition to downloading the policy, you need to apply systemd dropin, which is located in [`systemd/mullvadd_selinux.conf`](systemd/mullvad_selinux.conf) _(described below)_

gui and `mullvad-exclude` were not touched, i.e. they will have access to everything that a standard application has, therefore the goal is not to protect from the developer, in this implementation it is hardly possible
_(especially with `mullvad-exclude`, only if you don't use mullvad rpm repository and track every change of code before compiling it)_

## compiling and loading the module

Setting dependencies
```bash
dnf in selinux-policy-devel
```

Copying the repository and loading the module
```bash
git clone https://github.com/q-deltafractal/Mullvadd_selinux.git
cd Mullvadd_selinux
./mullvadd.sh
```

Applying dropin. Before use, you can comment on `execStartPre=` blocks in a dropin file if you don't use split tunnel _(aka `mullvad-exclude`) (to avoid mounting the deprecated cgroup v1)_
```bash
mkdir /etc/systemd/system/mullvad-daemon.service.d
cp systemd/mullvadd_selinux.conf /etc/systemd/system/mullvad-daemon.service.d
```

System reboot. Done

