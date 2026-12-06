#!/bin/bash
# usage: rq1.sh DEV "A1 A2 A3 A4" "S1 S2 S3 S4"
dev=$1; addr=$2; size=$3
sum=0; for b in $addr $size; do sum=$((sum + 16#$b)); done
cs=$(printf '%02X' $(( (128 - sum % 128) % 128 )))
msg="F0 41 $dev 00 00 00 30 11 $addr $size $cs F7"
echo ">> $msg"
amidi -p hw:1,0,0 -S "$msg" -d -t 1
