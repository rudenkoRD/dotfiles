#!/bin/sh
# taskwarrior-tui passes selected task uuids as args
task rc.confirmation=off rc.bulk=0 "$@" modify sch:tomorrow
