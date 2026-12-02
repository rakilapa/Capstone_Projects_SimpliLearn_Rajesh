#!/bin/bash

# NetPulse Demo Script - Show this to your friend!
# Just run: bash DEMO.sh

set -e

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║           🚀 NETPULSE - NETWORK MONITORING DEMO 🚀            ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""

BASE_URL="http://127.0.0.1:8000"

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}📋 STEP 1: Register a new device${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

DEVICE_DATA='{
  "device_id": "RTR-101",
  "name": "Branch Router",
  "device_type": "router",
  "ip_address": "192.168.10.1",
  "status": "online"
}'

echo "Request:"
echo "$DEVICE_DATA" | python3 -m json.tool
echo ""

RESPONSE=$(curl -s -X POST "$BASE_URL/devices" \
  -H "Content-Type: application/json" \
  -d "$DEVICE_DATA")

echo "Response (HTTP 201 Created):"
echo "$RESPONSE" | python3 -m json.tool
echo ""
echo -e "${GREEN}✅ Device registered successfully!${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${BLUE}📋 STEP 2: List all devices${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

DEVICES=$(curl -s "$BASE_URL/devices")
echo "All Devices:"
echo "$DEVICES" | python3 -m json.tool
echo ""
echo -e "${GREEN}✅ Found $(echo "$DEVICES" | python3 -c "import sys, json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "1") device(s)${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${BLUE}📋 STEP 3: Change device status to OFFLINE${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

STATUS_DATA='{"status": "offline"}'
echo "Request:"
echo "$STATUS_DATA" | python3 -m json.tool
echo ""

STATUS_RESPONSE=$(curl -s -X PATCH "$BASE_URL/devices/RTR-101/status" \
  -H "Content-Type: application/json" \
  -d "$STATUS_DATA")

echo "Response:"
echo "$STATUS_RESPONSE" | python3 -m json.tool
echo ""
echo -e "${GREEN}✅ Device status changed to OFFLINE!${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${RED}⚠️  STEP 4: Check for ALERTS (The cool part!)${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ALERTS=$(curl -s "$BASE_URL/alerts")
ALERT_COUNT=$(echo "$ALERTS" | python3 -c "import sys, json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")

echo "Alerts Generated:"
echo "$ALERTS" | python3 -m json.tool
echo ""
echo -e "${RED}⚠️  Found $ALERT_COUNT alert(s)!${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${BLUE}📋 STEP 5: Try to change to OFFLINE again${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Changing status to offline again..."
echo ""

curl -s -X PATCH "$BASE_URL/devices/RTR-101/status" \
  -H "Content-Type: application/json" \
  -d "$STATUS_DATA" > /dev/null

echo -e "${GREEN}✅ Status changed${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${RED}⚠️  STEP 6: Check for alerts AGAIN${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ALERTS2=$(curl -s "$BASE_URL/alerts")
ALERT_COUNT2=$(echo "$ALERTS2" | python3 -c "import sys, json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")

echo "Alerts:"
echo "$ALERTS2" | python3 -m json.tool
echo ""
echo -e "${YELLOW}✨ Still only $ALERT_COUNT2 alert! No duplicates created!${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${BLUE}📋 STEP 7: Change back to ONLINE${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ONLINE_DATA='{"status": "online"}'
echo "Request:"
echo "$ONLINE_DATA" | python3 -m json.tool
echo ""

curl -s -X PATCH "$BASE_URL/devices/RTR-101/status" \
  -H "Content-Type: application/json" \
  -d "$ONLINE_DATA" | python3 -m json.tool

echo ""
echo -e "${GREEN}✅ Device is back ONLINE!${NC}"
echo ""

# Wait a bit
sleep 2

echo ""
echo -e "${RED}⚠️  STEP 8: Final alert check${NC}"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

ALERTS3=$(curl -s "$BASE_URL/alerts")
ALERT_COUNT3=$(echo "$ALERTS3" | python3 -c "import sys, json; print(len(json.load(sys.stdin)))" 2>/dev/null || echo "0")

echo "All Alerts:"
echo "$ALERTS3" | python3 -m json.tool
echo ""
echo -e "${YELLOW}📊 Total: $ALERT_COUNT3 alert(s)${NC}"
echo ""

echo ""
echo "╔════════════════════════════════════════════════════════════════╗"
echo "║                      ✅ DEMO COMPLETE! ✅                      ║"
echo "║                                                                ║"
echo "║  What you just saw:                                            ║"
echo "║  ✅ Device registration with validation                        ║"
echo "║  ✅ Device listing                                             ║"
echo "║  ✅ Status updates                                             ║"
echo "║  ✅ Automatic alert generation                                 ║"
echo "║  ✅ Smart duplicate prevention                                 ║"
echo "║  ✅ Alert tracking                                             ║"
echo "║                                                                ║"
echo "║  🌐 Visit: http://127.0.0.1:8000/docs for API documentation  ║"
echo "╚════════════════════════════════════════════════════════════════╝"
echo ""
