#!/bin/bash
PRODUCT_ID="71c43ee5-62f5-4747-bd93-6967770ed0cc"
PRODUCT=$(curl -s http://localhost:3001/products/$PRODUCT_ID)
TITLE=$(echo "$PRODUCT" | jq -r '.product.title')
DESCRIPTION=$(echo "$PRODUCT" | jq -r '.product.description')

echo "Title: $TITLE"
echo "Description: $DESCRIPTION"
echo ""

if echo "$TITLE$DESCRIPTION" | grep -iq "rose\|flower\|plant"; then
    echo "✅ TEST PASSED - Contains flower/rose content!"
    exit 0
else
    echo "❌ TEST FAILED - No flower/rose content"
    exit 1
fi
