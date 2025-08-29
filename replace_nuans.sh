#!/bin/bash

find /Users/moi/development/nuuance -type f \( -name "*.dart" -o -name "*.xml" \) -print0 | while IFS= read -r -d $'\0' file; do
    echo "Processing $file..."
    sed -i '' 's/Nüans/Nuuance/g' "$file"
    sed -i '' 's/nüans/nuuance/g' "$file"
    sed -i '' 's/Nuans/Nuuance/g' "$file"
    sed -i '' 's/nuans/nuuance/g' "$file"
done

echo "Replacement complete."
