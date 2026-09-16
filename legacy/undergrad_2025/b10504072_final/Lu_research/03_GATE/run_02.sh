#!/bin/bash
vcs -f rtl_02.f -full64 -R -sverilog -debug_access+all +v2k +maxdelays -negdelay +neg_tchk +define+SDF+$1 
