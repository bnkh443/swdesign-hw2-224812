#!/bin/bash
# 예전 방식: 같은 포트(8090)에서 컨테이너를 지우고 새 판으로 다시 띄운다
IMAGE=ghcr.io/bnkh443/swdesign-hw2-224812

( for i in $(seq 1 25); do
  curl -s -o /dev/null -w "%{http_code}\n" localhost:8090/health
  sleep 0.2
done ) > codes.txt &
sleep 2
docker rm -f solo > /dev/null
docker run -d --name solo -p 8090:5000 $IMAGE:v0.2.0 > /dev/null
wait

echo "codes: $(tr '\n' ' ' < codes.txt)"
echo "failed: $(grep -vc 200 codes.txt) / 25"
