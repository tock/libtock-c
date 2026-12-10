#!/usr/bin/env bash

docker build -t libtock-c-newlib-4.6.0.20260123.2 .
id=$(docker create libtock-c-newlib-4.6.0.20260123.2)
docker cp $id:/libtock-c/newlib/libtock-newlib-4.6.0.20260123.2.zip libtock-newlib-4.6.0.20260123.2.zip
