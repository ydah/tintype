# Tintype benchmarks

Run these commands from the project root with JIT disabled. Set `LRAMA_DIR` to a checkout of [ruby/lrama at 0d6732b](https://github.com/ruby/lrama/tree/0d6732bb02b5208d15b22d2933fd6f8bf4ca5653).

```sh
LRAMA_DIR=../lrama ruby -Ilib bench/lexer.rb
ruby -Ilib bench/cli.rb
```

The lexer benchmark rotates three jobs over 100 rounds on `sample/sql.y` (461 lines, 10,901 bytes). Each lexer scans the same normalized input and compiled rules. The SVG job starts with the original bytes and includes normalization, lexing, and rendering. One warmup per job loads definitions and supplies the expected output. CI requires the ordered scan to take at least four times as long as the dispatch scan.

The CLI benchmark alternates 25 fresh processes per command. It compares `ruby -e 1` with `ruby -Ilib exe/tintype test/fixtures/calc.y`, including reading stdout. It checks each exit status and compares the HTML with the Ruby API result. Both scripts print the minimum, median, and maximum. Targets use minima.

## Linux results

The [GitHub Actions run for b1c15fa](https://github.com/ydah/tintype/actions/runs/52233019010) used Ubuntu 26.04 on x86-64. Both ends of the supported Ruby range met all three targets. The hosted runners differ from the two-core container used for the design estimates.

| Measurement | Target | [Ruby 3.3.14](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524925984) | [Ruby 4.1.0](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524925723) |
| --- | ---: | ---: | ---: |
| SVG | ≤ 6 ms | 3.416 ms | 3.651 ms |
| Ordered lexer | | 10.443 ms | 9.310 ms |
| Dispatch lexer | | 1.299 ms | 1.398 ms |
| Lexer speedup | ≥ 4× | 8.04× | 6.66× |
| Ruby startup | | 42.624 ms | 21.399 ms |
| CLI | | 48.150 ms | 26.349 ms |
| CLI overhead | ≤ 6 ms | +5.526 ms | +4.950 ms |

## Local results

macOS 26.3, arm64 Mac16,8, 12 logical CPUs, Ruby 3.4.13. This host was under heavy load. The CLI's median difference was 2.35 ms, but the difference of minima exceeded the target.

| Measurement | Target | Result | Median | Maximum |
| --- | ---: | ---: | ---: | ---: |
| SVG | ≤ 6 ms | 3.558 ms | 4.391 ms | 67.282 ms |
| Ordered lexer | | 10.169 ms | 26.009 ms | 144.661 ms |
| Dispatch lexer | | 1.401 ms | 1.596 ms | 57.529 ms |
| Lexer speedup | ≥ 4× | 7.26× | | |
| Ruby startup | | 53.833 ms | 84.641 ms | 191.732 ms |
| CLI | | 64.217 ms | 86.993 ms | 138.209 ms |
| CLI overhead | ≤ 6 ms | +10.384 ms | | |
