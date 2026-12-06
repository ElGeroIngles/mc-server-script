#!/bin/bash
# Setup:
# 1. Put this script inside the folder you want to create the server
# 2. Put in the same folder your modpack named as "local.mrpack"
#    (or a CurseForge modpack in .zip format: it will be converted for you)
# 3. Give permissions to this script and run it ("chmod +x init.sh")

set -e
cd "$(dirname "$0")"

JAR="server.jar"

# Check if Java is installed
if ! java -version >/dev/null 2>&1; then
    echo "No Java installation found. Install Java and rerun the script."
    exit 1
fi

# Check that the modpack is in the folder
if [ ! -f "local.mrpack" ]; then
    echo "local.mrpack was not found in this folder." >&2
    echo "Checking if the modpack is a .zip file..." >&2

    # Collect every .zip file of the folder
    zips=()
    for f in *.zip; do
        if [ -e "$f" ]; then
            zips+=("$f")
        fi
    done

    if [ "${#zips[@]}" -eq 0 ]; then
        echo "Error: no modpack was found in this folder" >&2
        exit 1
    elif [ "${#zips[@]}" -gt 1 ]; then
        echo "Error: more than one .zip file was found. Leave only the modpack and rerun the script" >&2
        exit 1
    fi

    zip_path="${zips[0]}"

    if ! command -v cursetomod >/dev/null 2>&1; then
        echo "No cursetomod installation found. Install cursetomod and rerun the script: https://github.com/Arimodu/curseforge-to-modrinth-cli" >&2
        exit 1
    fi

    echo "Modpack $zip_path found, converting it into a .mrpack file..." >&2
    cursetomod "$zip_path" local.mrpack

    # Only delete the old .zip if the conversion really produced the new file
    if [ ! -f "local.mrpack" ]; then
        echo "Error: the conversion failed, keeping the .zip" >&2
        exit 1
    fi

    echo "Modpack conversion done!" >&2
    rm "$zip_path"
fi

# Download mrpack4server
REPO="Patbox/mrpack4server"
API="https://api.github.com/repos/$REPO/releases/latest"

# Get latest release
data=$(curl -fsSL "$API") || {
    echo "Error: couldn't access GitHub" >&2
    exit 1
}

# Get only the .jar files that start with "mrpack4server-"
urls=$(printf '%s\n' "$data" |
    grep -o '"browser_download_url": *"[^"]*/mrpack4server-[^"/]*\.jar"' |
    sed 's/.*"\(https:[^"]*\)"$/\1/')

if [ -z "$urls" ]; then
    echo "Error: no .jar file was found" >&2
    exit 1
fi

# Ask for what file to download
echo "Select server installation:"
i=0
for u in $urls; do
    i=$((i + 1))
    echo "  $i) ${u##*/}"
done

# Ask until a valid answer is found
url=""
while [ -z "$url" ]; do
    printf 'Enter the number of the file to download: '
    read -r option || exit 1

    i=0
    for u in $urls; do
        i=$((i + 1))
        if [ "$option" = "$i" ]; then
            url=$u
        fi
    done

    if [ -z "$url" ]; then
        echo "Not a valid option"
    fi
done

# Download the file
file=${url##*/}
echo "Downloading $file..."

if curl -fL -o "$file.part" "$url"; then
    mv "$file.part" "$file" || exit 1
    echo "$file was downloaded successfully"
    mv "$file" "$JAR"
else
    rm -f "$file.part"
    echo "Error: the download failed" >&2
    exit 1
fi

# Create the server start script
read -r -p "How much RAM do you want to allocate? (Recommended: 4G) " RAM
RAM=${RAM:-4G}

cat > start.sh <<EOF
java -Xmx$RAM -Xms$RAM -jar $JAR nogui
pause
EOF

# Ask for eula confirmation: https://aka.ms/MinecraftEULA
read -r -p "Do you agree with the EULA (https://aka.ms/MinecraftEULA)? [Y/n] " answer

case "$answer" in
    ""|[Yy])
        echo "eula=true" > eula.txt
        ;;
    [Nn])
        exit 0
        ;;
    *)
        echo "Something unexpected happened"
        exit 1
        ;;
esac

# Give permissions and start server
chmod +x start.sh
./start.sh
