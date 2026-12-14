# vim: sw=4:ts=4:et


%define relabel_files() \
restorecon /usr/bin/mullvad-daemon; \
restorecon -R /etc/mullvad-vpn; \
restorecon -R /var/log/mullvad-vpn; \
restorecon -R /var/cache/mullvad-vpn; \

%define selinux_policyver 45.28-1

Name:   mullvadd_selinux
Version:	1.0
Release:	1%{?dist}
Summary:	SELinux policy module for mullvad-daemon

Group:	System Environment/Base
License:	MIT
# This is an example. You will need to change it.
# For a complete guide on packaging your policy
# see https://fedoraproject.org/wiki/SELinux/IndependentPolicy
URL:		https://github.com/q-deltafractal/Mullvadd_selinux
Source0:	mullvadd.pp
Source1:	mullvadd.if


Requires: policycoreutils-python-utils, libselinux-utils
Requires(post): selinux-policy-base >= %{selinux_policyver}, policycoreutils-python-utils
Requires(postun): policycoreutils-python-utils
BuildArch: noarch

%description
This package installs and sets up the SELinux policy security module for mullvad-daemon.

%install
install -d %{buildroot}%{_datadir}/selinux/packages
install -m 644 %{SOURCE0} %{buildroot}%{_datadir}/selinux/packages
install -d %{buildroot}%{_datadir}/selinux/devel/include/contrib
install -m 644 %{SOURCE1} %{buildroot}%{_datadir}/selinux/devel/include/contrib/


%post
semodule -n -i %{_datadir}/selinux/packages/mullvadd.pp

if [ $1 -eq 1 ]; then

fi
if /usr/sbin/selinuxenabled ; then
    /usr/sbin/load_policy
    %relabel_files
fi;
exit 0

%postun
if [ $1 -eq 0 ]; then

    semodule -n -r mullvadd
    if /usr/sbin/selinuxenabled ; then
       /usr/sbin/load_policy
       %relabel_files
    fi;
fi;
exit 0

%files
%attr(0600,root,root) %{_datadir}/selinux/packages/mullvadd.pp
%{_datadir}/selinux/devel/include/contrib/mullvadd.if


%changelog
* Mon Dec 14 2026 q-deltafractal 283445376+q-deltafractal@users.noreply.github.com 1.0-1
- Initial version

