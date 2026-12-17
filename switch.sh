CONF=~/swdesign/deploy/default.conf

if ! docker exec proxy wget -qO- -T 2 http://$1:5000/health | grep -q ok; then
  echo "health check failed: keep current target"
  exit 1
fi

( for i in $(seq 1 25); do
  curl -s -o /dev/null -w "%{http_code}\n" localhost:8080/health
  sleep 0.2
done ) > codes.txt &
sleep 2

start=$(date +%s%N)
sed -i "s#http://[a-z]*:5000#http://$1:5000#" $CONF
docker exec proxy nginx -s reload > /dev/null 2>&1
end=$(date +%s%N)
wait

echo "switched to $1 in $(( (end - start) / 1000000 )) ms"
echo "codes: $(tr '\n' ' ' < codes.txt)"
echo "failed: $(grep -vc 200 codes.txt) / 25"
