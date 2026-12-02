#!/bin/zsh
# batch_newconv.sh <묶음...> — 새 회화 묶음을 Grok 에 차례로 보내고 답을 잰다(한도·실패면 멈춤). 프롬프트 = tools/newconv_th.py plan
cd ~/talkverse/th
for b in "$@"; do
  [ -s data/review/newconv/${b}_grok.md ] && { echo "$b 이미 있음"; continue; }
  r=$(/usr/bin/python3 tools/grok/gk.py data/review/newconv/${b}_prompt.md data/review/newconv/${b}_grok.md 2>&1 | tail -1)
  echo "$b $r"
  case "$r" in OK*) ~/venvs/th/bin/python tools/newconv_th.py parse corpus/analysis_th_tiers.csv $b 2>&1 | tail -1;; *) break;; esac
  sleep 20
done
echo ALLDONE
