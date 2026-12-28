#!/bin/bash
node derle.mjs galeri >/dev/null; cp cikti/galeri.js cikti/gor_g.js; sed 's#/_c/gor.js#/_c/galeri.js#' araclar/gor.mjs > araclar/_g.mjs; W=1440 H=900 timeout 500 node araclar/_g.mjs "$1"
