# swdesign-hw2: 좌석 예약 API 릴리스 자동화와 무중단 배포

- API: GET /health (상태와 판 번호), GET /seats (빈 좌석)
- 이미지: ghcr.io/bnkh443/swdesign-hw2-224812:v0.1.0, v0.2.0
- 포트: blue 8081, green 8082, nginx proxy 8080

## 실행 순서

### 1. 릴리스
v로 시작하는 태그를 push하면 release 워크플로가 테스트를 돌리고,
통과했을 때만 이미지를 ghcr.io에 올린다.

    git tag v0.2.0
    git push origin v0.2.0

### 2. 컨테이너 실행

    IMAGE=ghcr.io/bnkh443/swdesign-hw2-224812
    docker network create cdnet
    docker run -d --name blue --network cdnet -p 8081:5000 $IMAGE:v0.1.0
    docker run -d --name green --network cdnet -p 8082:5000 $IMAGE:v0.2.0
    mkdir -p ~/swdesign/deploy
    printf 'server {\n listen 80;\n location / {\n' > ~/swdesign/deploy/default.conf
    printf ' proxy_pass http://blue:5000;\n }\n}\n' >> ~/swdesign/deploy/default.conf
    docker run -d --name proxy --network cdnet -p 8080:80 \
      -v ~/swdesign/deploy:/etc/nginx/conf.d:ro nginx:alpine

### 3. 전환
green의 /health가 정상일 때만 nginx 대상을 green으로 바꾼다.

    bash switch.sh green

같은 포트 교체와의 비교:

    docker run -d --name solo -p 8090:5000 $IMAGE:v0.1.0
    bash replace_test.sh

### 4. 되돌리기

    time bash switch.sh blue

### 기능 깃발
같은 이미지에서 환경 변수만 바꿔 /seats의 층 정보를 켜고 끈다.

    docker run -d --name green --network cdnet -p 8082:5000 -e FEATURE_SEAT_FLOOR=on $IMAGE:v0.2.0

## 측정 결과

| 항목 | 결과 |
| --- | --- |
| 같은 포트 교체 | 실패 3 / 25 |
| 블루그린 전환 | 실패 0 / 25, 98 ms |
| 되돌리기 | 실패 0 / 25, 98 ms |
