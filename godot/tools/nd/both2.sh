#!/bin/bash
# like both.sh for the archery: the original gets the same wallet and clock by --net
n=$1; a=$2; O=/tmp/god/out; export R=${R:-844x390}; rm -f $O/B_${n}_*; IFS='|' read -ra L <<<"$a"
(T=${T:-56} /tmp/nd/orig.sh su B_${n}o --out=$O/B_${n}_o --seed=5 --net=/tmp/nd/net.json "${L[@]}" >/dev/null) & (T=${T:-56} /tmp/god/ndr.sh B_${n}n --nd=su "--nda=--out=$O/B_${n}_n|--seed=5|$a" | grep -A3 'SCRIPT') & wait
