#!/bin/bash
# both.sh name game "args|args": the user's own build and the app in the same state, pictures out/B_name_{o,n}*.png
n=$1; g=$2; a=$3; O=/tmp/god/out; export R=${R:-1266x585}; rm -f $O/B_${n}_*
if [ $g = mr ]; then echo use mrs; exit; fi
IFS='|' read -ra L <<<"$a"
(T=${T:-58} /tmp/nd/orig.sh $g B_${n}o --out=$O/B_${n}_o --seed=5 "${L[@]}" >/dev/null) & (T=${T:-58} /tmp/god/ndr.sh B_${n}n --nd=$g "--nda=--out=$O/B_${n}_n|--seed=5|$a" | grep -A3 'SCRIPT') & wait
