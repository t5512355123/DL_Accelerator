#!/bin/bash
vcs -f rtl_03.f  -pvalue+CYCLE=20 +define+SDF_POST -full64 -R -sverilog -debug_access+all +v2k +maxdelays -negdelay +neg_tchk