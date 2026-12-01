#!/bin/bash

tmp_dir=$(mktemp -d)

benchmark() {
    name=$1

    cp "$tmp_dir/archive.tar" "$tmp_dir/input.tar"

    original_size=$(stat -c%s "$tmp_dir/archive.tar")

    start=$(date +%s.%N)

    case "$name" in
        gzip) gzip -c "$tmp_dir/input.tar" > "$tmp_dir/archive.tar.compressed" 2>/dev/null ;;
        bzip2) bzip2 -c "$tmp_dir/input.tar" > "$tmp_dir/archive.tar.compressed" 2>/dev/null ;;
        xz) xz -c "$tmp_dir/input.tar" > "$tmp_dir/archive.tar.compressed" 2>/dev/null ;;
        zstd) zstd -q -f "$tmp_dir/input.tar" -o "$tmp_dir/archive.tar.compressed" 2>/dev/null ;;
        lz4) lz4 -f "$tmp_dir/input.tar" "$tmp_dir/archive.tar.compressed" >/dev/null 2>&1 ;;
        7z) 7z a -y -t7z "$tmp_dir/archive.tar.compressed" "$tmp_dir/input.tar" >/dev/null 2>&1 ;;
    esac

    end=$(date +%s.%N)
    compress_time=$(echo "$end - $start" | bc -l)

    compressed_size=$(stat -c%s "$tmp_dir/archive.tar.compressed")

    ratio=$(LC_NUMERIC=C printf "%.1f" "$(($compressed_size * 100 / $original_size))")

    start=$(date +%s.%N)

    case "$name" in
        gzip) gzip -d -k -f "$tmp_dir/archive.tar.compressed" >/dev/null 2>&1 ;;
        bzip2) bzip2 -d -k -f "$tmp_dir/archive.tar.compressed" >/dev/null 2>&1 ;;
        xz) xz -d -k -f "$tmp_dir/archive.tar.compressed" >/dev/null 2>&1 ;;
        zstd) zstd -q -d -f "$tmp_dir/archive.tar.compressed" -o "$tmp_dir/restored.tar" >/dev/null 2>&1 ;;
        lz4) lz4 -d -f "$tmp_dir/archive.tar.compressed" "$tmp_dir/restored.tar" >/dev/null 2>&1 ;;
        7z)
            mkdir -p "$tmp_dir/extracted"
            7z x -y "$tmp_dir/archive.tar.compressed" -o"$tmp_dir/extracted" >/dev/null 2>&1
        ;;
    esac

    end=$(date +%s.%N)
    decompress_time=$(echo "$end - $start" | bc -l)

    printf "%s\t%s\t%s\t%s%%\n" "$name" "$compress_time" "$decompress_time" "$ratio"

    rm -rf "$tmp_dir/input.tar" "$tmp_dir/archive.tar.compressed" "$tmp_dir/restored.tar" "$tmp_dir/extracted"
}

for dir in "$@"; do

    echo "$dir"
    printf "name\tcompress\tdecompress\tratio\n"

    tar cf "$tmp_dir/archive.tar" \
        -C "$(dirname "$dir")" "$(basename "$dir")"

    benchmark gzip
    benchmark bzip2
    benchmark xz
    benchmark zstd
    benchmark lz4
    benchmark 7z

    rm -f "$tmp_dir/archive.tar"

    echo
done

rm -rf "$tmp_dir"
