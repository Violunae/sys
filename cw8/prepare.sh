#!/bin/bash

mkdir -p /tmp/data/random /tmp/data/empty /tmp/data/various

for i in {1..5}; do
    dd if=/dev/urandom of=/tmp/data/random/file$i bs=1M count=5 status=none
done

for i in {1..5}; do
    dd if=/dev/zero of=/tmp/data/empty/file$i bs=1M count=5 status=none
done