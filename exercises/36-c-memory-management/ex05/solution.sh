#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: matrix-stats.sh R C" >&2; exit 2; fi
parse_dim() {
  local raw=$1
  if [[ ! $raw =~ ^0*([0-9]{1,3})$ ]]; then return 1; fi
  local value=$((10#${BASH_REMATCH[1]}))
  if [ "$value" -lt 1 ] || [ "$value" -gt 100 ]; then return 1; fi
  printf '%d' "$value"
}
if ! r=$(parse_dim "$1"); then echo "usage: matrix-stats.sh R C" >&2; exit 2; fi
if ! c=$(parse_dim "$2"); then echo "usage: matrix-stats.sh R C" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/matrix.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    if (argc != 3) {
        return 2;
    }
    int rows = atoi(argv[1]);
    int cols = atoi(argv[2]);
    int **matrix = malloc((size_t)rows * sizeof *matrix);
    if (!matrix) {
        return 1;
    }
    for (int i = 0; i < rows; i++) {
        matrix[i] = calloc((size_t)cols, sizeof *matrix[i]);
        if (!matrix[i]) {
            for (int k = 0; k < i; k++) {
                free(matrix[k]);
            }
            free(matrix);
            return 1;
        }
    }
    long long total = 0;
    long long diag = 0;
    long long top = 0;
    long long bottom = 0;
    int min_dim = rows < cols ? rows : cols;
    for (int i = 0; i < rows; i++) {
        for (int j = 0; j < cols; j++) {
            matrix[i][j] = (i + 1) * (j + 1);
            total += matrix[i][j];
            if (i == j && i < min_dim) {
                diag += matrix[i][j];
            }
            if (i == 0) {
                top += matrix[i][j];
            }
            if (i == rows - 1) {
                bottom += matrix[i][j];
            }
        }
    }
    printf("rows=%d cols=%d total=%lld diag=%lld top=%lld bottom=%lld\n",
           rows, cols, total, diag, top, bottom);
    for (int i = 0; i < rows; i++) {
        free(matrix[i]);
    }
    free(matrix);
    matrix = NULL;
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/matrix.c" -o "$tmp/matrix"
"$tmp/matrix" "$r" "$c"
