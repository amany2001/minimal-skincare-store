# Render each slide of slides.html to portfolio/mockups/NN-name.png with headless Edge.
cd "$(dirname "$0")/.."
EDGE="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
SRC="file:///$(cd mockup-source && pwd -W)/slides.html"
mkdir -p mockups
names=(01-cover 02-discover 03-product 04-cart-checkout 05-orders 06-bilingual 07-project-overview)
for i in "${!names[@]}"; do
  n=$((i+1))
  [ -n "$1" ] && [ "$1" != "$n" ] && continue
  "$EDGE" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --window-size=1600,1200 --virtual-time-budget=6000 \
    --screenshot="$(pwd -W)/mockups/${names[$i]}.png" "$SRC?s=$n" 2>/dev/null
done
ls -la mockups
