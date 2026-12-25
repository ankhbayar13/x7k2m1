#!/bin/bash
# horse race, both builds one after the other (the pictures have a fixed place)
n=$1; O=/tmp/god/out; export R=${R:-844x390}; W=/home/claude/w/gd; rm -f $W/*
T=50 /tmp/nd/orig.sh mr B_${n}o "--shot=$2" >/dev/null; for f in $W/*.png; do mv $f $O/B_${n}_o_$(basename $f); done
T=50 /tmp/god/ndr.sh B_${n}n --nd=mr "--nda=--shot=$2" | grep -A3 SCRIPT; for f in $W/*.png; do mv $f $O/B_${n}_n_$(basename $f); done
