#!/bin/bash
conf="$1" # s1, ..., s8
/usr/bin/time -f "\t%U user,\t%S system,\t%e elapsed,\t%Mk maxresident" java -jar ../../jars/continuous-trace-builder.jar --type constraint-based --config ../apros-configurations/"$conf".conf --dataset dataset_.bin
