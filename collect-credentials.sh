#!/bin/bash
# This would use Claude's browser automation
# For now, will guide user through manual collection

echo "Opening API signup pages..."
echo ""
echo "1. Google Gemini - https://aistudio.google.com/app/apikey"
echo "2. Groq - https://console.groq.com/keys"
echo "3. Cloudinary - https://cloudinary.com/users/register/free"
echo "4. Neon - https://console.neon.tech/signup"
echo "5. Upstash - https://console.upstash.com/login"
echo ""
echo "I'll open these in your browser..."

# Open pages
open "https://aistudio.google.com/app/apikey" 2>/dev/null || echo "Please visit manually"
sleep 2
open "https://console.groq.com/keys" 2>/dev/null
sleep 2
open "https://cloudinary.com/users/register/free" 2>/dev/null
sleep 2
open "https://console.neon.tech/signup" 2>/dev/null
sleep 2
open "https://console.upstash.com/login" 2>/dev/null

echo ""
echo "Please collect your API keys and credentials..."
