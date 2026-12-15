## mullvadd selinux

SELinux module for mullvad-daemon. Its purpose is to limit rootful daemon only to the necessary SELinux types, retaining all its (almost) functionality. Only fedora-based distributions are supported.

Works only with static `/etc/resolv.conf`. To use the policy with `systemd-resolved`, remove and create a new `/etc/resolv.conf` with content from `/run/systemd/resolve/stub-resolv.conf`

To add to the policy, the repository also has a [dropin file](mullvadd_selinux_dropin.conf) for the mullvad service _(mounting cgroup v1 and forcing `resolv.conf` type)_

gui and `mullvad-exclude` were not touched, i.e. they will have access to everything that a standard application has, therefore the goal is not to protect from the developer, in this implementation it is hardly possible
_(especially with `mullvad-exclude`, only if you don't use mullvad rpm repository and track every change of code before compiling it)_

## compiling and loading the module with rpm

Setting dependencies
```bash
dnf in selinux-policy-devel
```

Copying the repository and compiling the module
```bash
git clone https://github.com/q-deltafractal/Mullvadd_selinux.git
cd Mullvadd_selinux
./mullvadd.sh
```

Install policy
```bash
dnf in rpm/noarch/*.rpm 
```

System reboot. Done

To uninstall execute
```
dnf rm mullvadd_selinux
```

## compiling and loading the module without rpm

Instead of `./mullvadd.sh` use
```bash
./mullvadd.sh -i
```

Apply dropin
```
mkdir /etc/systemd/system/mullvad-daemon.service.d
cp mullvadd_selinux_dropin.conf /etc/systemd/system/mullvad-daemon.service.d
```

System reboot too. Done

To uninstall execute
```bash
./mullvadd.sh -r
```

## Additionally

If you don't use split tunnel _(aka `mullvad-exclude`)_ you can create your dropin in `/etc/systemd/system/mullvad-daemon.service.d/mullvadd_selinux_local.conf` with content
```
[Service]
ExecStartPre=
```
_(to avoid mounting the deprecated cgroup v1)_
