#!/bin/bash
set -e

module_dir="/opt/puppetlabs/puppet/modules_local"
cachedir="/var/cache/puppet-ubuntudesktop/"
sdir="$(dirname $(readlink -f $0))"


if [ -d "$cachedir" ];then
        age="$(( $(date +%s) - $(stat -c %Y $cachedir) ))"
	if [ "$age" -gt "$(( 3600 * 24 * 8 ))" ];then
	   echo "sudo rm -rvf ${cachedir?}/*"
	   sudo rm -rvf "${cachedir?}/*"
	else
	   echo "INFO: Cache not old enough, delete cachedir for reinstall:"
	   echo "Optional: sudo rm -rf ${cachedir?CACHEDIR}/*"
	fi
fi

echo 
set -x
sudo mkdir -p $module_dir
sudo bash -c "r10k puppetfile install --puppetfile=Puppetfile -v --moduledir=${module_dir}"
sudo ln -snf ${sdir} $module_dir/ubuntudesktop
sudo /opt/puppetlabs/bin/puppet apply \
   --modulepath $module_dir \
   ${sdir}/manifests/local.pp  --test $@
echo
