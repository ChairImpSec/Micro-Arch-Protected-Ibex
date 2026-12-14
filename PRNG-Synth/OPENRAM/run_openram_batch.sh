#!/usr/bin/env bash
# Generates the OpenRAM (freepdk45) SRAM macros for the memory comparison:
# 1RW (port-matched to coco-ibex ram_1p) at 1k/4k/16k/32k/64k bit, plus a
# 1RW+1R 64k point extending the existing 1RW+1R scaling table. All single
# bank (this OpenRAM allows rows*words_per_row <= 4096, so 2048 words fit).
# Runs all configs in parallel in the vlsida/openram-ubuntu Docker image.
# Area = LEF SIZE; summary: OPENRAM/sram_batch_summary.txt
set -u
cd "$(dirname "$0")"
HERE=$PWD
OR="${OPENRAM_ROOT:-$HOME/OpenRAM}"
CONFIGS="${CONFIGS:-sram_1rw_32x32_config.py sram_1rw_128x32_config.py sram_1rw_512x32_config.py sram_1rw_1024x32_config.py sram_1rw_2048x32_config.py sram_1rw1r_2048x32_config.py}"

for C in $CONFIGS; do
    TAG=${C%_config.py}
    mkdir -p "tmp_$TAG"
    docker run --rm \
        -v "$OR:$OR" -v "$HERE:$HERE" -w "$OR" \
        -e OPENRAM_HOME="$OR/compiler" -e OPENRAM_TECH="$OR/technology" \
        -e PYTHONPATH="$OR/compiler" -e OPENRAM_TMP="$HERE/tmp_$TAG/" \
        -v /etc/passwd:/etc/passwd:ro -v /etc/group:/etc/group:ro \
        --user "$(id -u):$(id -g)" \
        vlsida/openram-ubuntu:latest \
        python3 sram_compiler.py "$HERE/$C" > "${TAG}_docker.log" 2>&1 &
done
wait

{
    echo "OpenRAM SRAM batch summary - $(date)"
    echo "config,bits,width_um,height_um,area_um2,um2_per_bit"
    for C in $CONFIGS; do
        TAG=${C%_config.py}
        OUTNAME=$(sed -n 's/.*"\([^"]*\)".*/\1/p' "$C" | tail -1)
        OUT="$HERE/$OUTNAME"
        NAME=$(sed -n 's/^output_name = "\(.*\)"/\1/p' "$C")
        WORDS=$(sed -n 's/^num_words = //p' "$C")
        LEF="$OUT/$NAME.lef"
        if [ ! -f "$LEF" ]; then echo "$TAG,$((WORDS*32)),MISSING,MISSING,MISSING,MISSING"; continue; fi
        read -r WX HY < <(awk '/^ *SIZE/{print $2, $4; exit}' "$LEF")
        python3 -c "w=$WX; h=$HY; b=$((WORDS*32)); print(f'$TAG,{b},{w},{h},{w*h:.2f},{w*h/b:.4f}')"
    done
} | tee sram_batch_summary.txt
