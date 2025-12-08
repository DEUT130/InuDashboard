#!/bin/bash
# Public 역할 권한 자동 설정 스크립트

echo "🔐 Public 역할 권한 설정 시작..."

# Superset 컨테이너에서 명령 실행
docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can read" \
  --view-menu Dashboard

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can read" \
  --view-menu Chart

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can read" \
  --view-menu Dataset

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can dashboard" \
  --view-menu Superset

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can slice" \
  --view-menu Superset

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can explore" \
  --view-menu Superset

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can explore json" \
  --view-menu Superset

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "all datasource access" \
  --view-menu all_datasource_access

docker-compose exec -T superset superset fab add-permission-role \
  --role Public \
  --permission "can get embedded" \
  --view-menu Dashboard

echo "✅ Public 역할 권한 설정 완료!"
echo "시크릿 모드에서 테스트해보세요."



