# Tintype benchmarks

Run these commands from the project root with JIT disabled. Set `LRAMA_DIR` to a checkout of [ruby/lrama at 0d6732b](https://github.com/ruby/lrama/tree/0d6732bb02b5208d15b22d2933fd6f8bf4ca5653).

```sh
LRAMA_DIR=../lrama ruby -Ilib bench/lexer.rb
ruby -Ilib bench/cli.rb
```

The lexer benchmark rotates three jobs over 100 rounds on `sample/sql.y` (461 lines, 10,901 bytes). Each lexer scans the same normalized input and compiled rules. The SVG job starts with the original bytes and includes normalization, lexing, and rendering. One warmup per job loads definitions and supplies the expected output. The benchmark compares both token streams before timing, merging adjacent plain text. CI requires the ordered scan to take at least four times as long as the dispatch scan.

The CLI benchmark alternates 25 fresh processes per command. It compares `ruby -e 1` with `ruby -Ilib exe/tintype test/fixtures/calc.y`, including reading stdout. It checks each exit status and compares the HTML with the Ruby API result. Both scripts print the minimum, median, and maximum. Targets use minima.

## Linux results

[Run 52233733499 on 7c5d42f](https://github.com/ydah/tintype/actions/runs/52233733499) measured the compiler that reuses first-byte sets across states. All four jobs met the SVG and lexer targets. CLI overhead exceeded 6 ms in each job. Ruby startup alone varied between runs, so the measurements do not isolate the effect of the compiler change on CLI latency.

| Ruby on Linux x86-64 | SVG (≤ 6 ms) | Lexer speedup (≥ 4×) | CLI overhead (≤ 6 ms) |
| --- | ---: | ---: | ---: |
| 3.3.14 | 5.407 ms | 8.07× | +6.252 ms |
| 3.4.13 | 5.075 ms | 7.66× | +6.460 ms |
| 4.0.10 | 4.817 ms | 6.40× | +6.998 ms |
| 4.1.0 | 5.834 ms | 6.49× | +7.276 ms |

## Linux baseline

The [GitHub Actions run for b1c15fa](https://github.com/ydah/tintype/actions/runs/52233019010) used Ubuntu 26.04 on x86-64. Ruby 3.3 and 4.1 met all three targets. Ruby 3.4 and 4.0 missed the CLI target. The hosted runners differ from the two-core container used for the design estimates.

| Measurement | Target | [Ruby 3.3.14](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524925984) | [Ruby 4.1.0](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524925723) |
| --- | ---: | ---: | ---: |
| SVG | ≤ 6 ms | 3.416 ms | 3.651 ms |
| Ordered lexer | | 10.443 ms | 9.310 ms |
| Dispatch lexer | | 1.299 ms | 1.398 ms |
| Lexer speedup | ≥ 4× | 8.04× | 6.66× |
| Ruby startup | | 42.624 ms | 21.399 ms |
| CLI | | 48.150 ms | 26.349 ms |
| CLI overhead | ≤ 6 ms | +5.526 ms | +4.950 ms |

| Measurement | Target | [Ruby 3.4.13](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524926104) | [Ruby 4.0.10](https://github.com/ydah/tintype/actions/runs/52233019010/job/161524926035) |
| --- | ---: | ---: | ---: |
| SVG | ≤ 6 ms | 4.101 ms | 3.982 ms |
| Ordered lexer | | 11.529 ms | 10.651 ms |
| Dispatch lexer | | 1.459 ms | 1.510 ms |
| Lexer speedup | ≥ 4× | 7.90× | 7.05× |
| Ruby startup | | 35.387 ms | 32.183 ms |
| CLI | | 42.595 ms | 38.715 ms |
| CLI overhead | ≤ 6 ms | +7.208 ms | +6.533 ms |

## Local results

macOS 26.3, arm64 Mac16,8, 12 logical CPUs, Ruby 3.4.13. This host was under heavy load. CLI overhead exceeded the target both before (+10.384 ms) and after the compiler change. The table shows the later run.

| Measurement | Target | Result | Median | Maximum |
| --- | ---: | ---: | ---: | ---: |
| SVG | ≤ 6 ms | 3.438 ms | 4.883 ms | 51.788 ms |
| Ordered lexer | | 10.019 ms | 14.834 ms | 69.455 ms |
| Dispatch lexer | | 1.402 ms | 1.746 ms | 22.333 ms |
| Lexer speedup | ≥ 4× | 7.15× | | |
| Ruby startup | | 45.430 ms | 60.592 ms | 83.409 ms |
| CLI | | 56.775 ms | 72.183 ms | 85.955 ms |
| CLI overhead | ≤ 6 ms | +11.345 ms | | |
