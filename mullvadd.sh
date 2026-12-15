#!/bin/sh -e

# -u|--update  - for audit2allow AVC logs
# -i|--install - bild and install policy 
# -r|--remove  - remove policy
# without arg  - bild and pack policy 

DIRNAME=`dirname $0`
cd $DIRNAME
USAGE="$0 [--update | --install | --remove]"

need_root() {
    if [ `id -u` != 0 ]; then
        echo 'You must be root to run this script'
        exit 1
    fi
}

build_policy() {
    echo "Building and Loading Policy"
    set -x
    make -f /usr/share/selinux/devel/Makefile mullvadd.pp || exit
}

if [ $# -eq 1 ]; then
    case "$1" in
        -u|--update)
            time=`ls -l --time-style="+%x %X" mullvadd.te | awk '{ printf "%s %s", $6, $7 }'`
            rules=`ausearch --start $time -m avc --raw -se mullvadd`
            if [ x"$rules" != "x" ] ; then
                echo "Found avc's to update policy with"
                echo -e "$rules" | audit2allow -R
                echo "Do you want these changes added to policy [y/n]?"
                read ANS
                if [ "$ANS" = "y" -o "$ANS" = "Y" ] ; then
                    echo "Updating policy"
                    echo -e "$rules" | audit2allow -R >> mullvadd.te
                    # Fall though and rebuild policy
                else
                    exit 0
                fi
            else
                echo "No new avcs found"
                exit 0
            fi ;;
        -i|--install)
            need_root
            build_policy
            /usr/sbin/semodule -i mullvadd.pp
        
            # Fixing the file context
            /sbin/restorecon -F -v /usr/bin/mullvad-daemon
            /sbin/restorecon -F -R -v /etc/mullvad-vpn
            /sbin/restorecon -F -R -v /var/log/mullvad-vpn
            /sbin/restorecon -F -R -v /var/cache/mullvad-vpn
            exit 0
            ;;
        -r|--remove)
            need_root
            /usr/sbin/semodule -r mullvadd
            exit 0
            ;;
    esac

elif [ $# -ge 2 ] ; then
	echo -e $USAGE
	exit 1
fi

build_policy

# Generate a rpm package for the newly generated policy
pwd=$(pwd)
rpmbuild --define "_sourcedir ${pwd}" --define "_specdir ${pwd}" --define "_builddir ${pwd}" --define "_srcrpmdir ${pwd}/rpm/src" --define "_rpmdir ${pwd}/rpm" --define "_buildrootdir ${pwd}/.build" -ba mullvadd_selinux.spec
