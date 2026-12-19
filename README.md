# OSLA — Open-source Licence Agreements

[![CI](https://github.com/kleinpanic/OSLA/actions/workflows/ci.yml/badge.svg)](https://github.com/kleinpanic/OSLA/actions/workflows/ci.yml)

OSLA is a small C command-line tool that writes a `LICENSE` file from a local, offline set of license texts. It fills in the year and copyright holder from your config, resolves short aliases (`gpl`, `apache`, `bsd-3`, …), and can list, describe and search the bundled licenses — including non-software ones (Creative Commons, CERN OHL, SIL OFL).

## Usage

```bash
osla mit                 # write ./LICENSE using the MIT template
osla apache --stdout     # print Apache-2.0 to stdout instead
osla --default           # use default_license from your config
osla --list              # list licenses and their aliases
osla -D gpl-3.0          # show a short description of a license
osla --search gnu        # find licenses by keyword
```

`osla <license>` writes `LICENSE` in the current directory, overwriting any existing file, and prints `Generated LICENSE file.`

### Options

| Flag | What it does |
| --- | --- |
| `-h`, `--help` | Show usage. |
| `-v`, `--version` | Print the version (`1.0.0`). |
| `-d`, `--default` | Use `default_license` from the config file instead of a named license. |
| `-l`, `--list` | List every bundled license with its alias. |
| `-D`, `--description <license>` | Print the description for a license. Takes the full short name (e.g. `gpl-3.0`), not an alias. |
| `--search <keyword>` | Case-insensitive match against license short names and the first line of each license text. |
| `--stdout` | Print the generated license instead of writing `LICENSE`. |
| `--debug` | Print debug messages to stderr. |

The license argument can be a short name or an alias (aliases are case-insensitive). Only the first non-flag argument is used.

### Placeholders

When generating, these tokens are replaced with `year` and `author` from your config:

- year: `<YEAR>`, `[year]`, `[yyyy]`
- author: `<AUTHOR>`, `<COPYRIGHT HOLDER>`, `[copyright holder]`, `[fullname]`, `[name of copyright owner]`

Templates without a copyright line (GPL, MPL, CC, etc.) are written as-is.

## Supported licenses

| Short name | Alias |
| --- | --- |
| `apache-2.0` | `apache` |
| `boost` | `boost` |
| `bsd-2-clause` | `bsd-2` |
| `bsd-3-clause` | `bsd-3` |
| `cc-by-4.0` | `cc-by` |
| `cc-by-sa-4.0` | `cc-by-sa` |
| `cc0-1.0` | `cc0` |
| `cern-ohl-p-2.0` | `cern-ohl-p` |
| `cern-ohl-s-2.0` | `cern-ohl-s` |
| `cern-ohl-w-2.0` | `cern-ohl-w` |
| `gnu-agplv-3.0` | `agpl` |
| `gnu-lgplv-3.0` | `lgpl` |
| `gpl-3.0` | `gpl` |
| `mit` | `mit` |
| `mpl-2.0` | `mpl` |
| `sil-ofl-1.1` | `sil-ofl` |
| `unlicense` | `ul` |
| `wtfpl-2.0` | `wtfpl` |

## Configuration

OSLA reads `~/.config/OSLA/osla.conf`. If it doesn't exist, OSLA creates it on first run with:

```ini
author=author
year=2025
default_license=mit
```

Set `author` and `year` to what you want in generated licenses, and `default_license` to whatever `--default` should use. Lines without `=` are ignored.

## Build and install

Requires a C11 compiler (`gcc`) and `make`. On Linux the binary is linked statically.

```bash
make            # builds ./osla
make test       # runs tests/run.sh against the built binary
```

### Install

```bash
make
sudo make install
```

| Platform | Default `PREFIX` | Binary | License data |
| --- | --- | --- | --- |
| Linux | `/usr/local` | `$PREFIX/bin/osla` | `$PREFIX/share/osla/{licenses,descriptions}` |
| macOS | `~/.local` | `$PREFIX/bin/osla` | `$PREFIX/share/osla/{licenses,descriptions}` |

On macOS the default prefix is in your home directory, so `make install` works without `sudo`.

The data directory is compiled into the binary, so pass the same `PREFIX` to both steps if you change it, e.g. `make PREFIX=/opt/osla && sudo make install PREFIX=/opt/osla` (run `make clean` first if you already built with a different prefix).

`make install` also copies `config/osla.conf` to `$HOME/.config/OSLA/osla.conf`, replacing any config already there. Under `sudo`, `$HOME` may be root's home rather than yours; OSLA will still create your config on first run.

`make uninstall` removes the binary, the license data and `$HOME/.config/OSLA`.

### Run without installing

Point `OSLA_DATADIR` at the repo so OSLA uses the local `licenses/` and `descriptions/`:

```bash
source <(make local-env)
./osla --list
```

`OSLA_DATADIR` overrides the compiled-in data directory whenever it is set.

## Project structure

```plaintext
osla/
├── src/
│   ├── main.c                # argument parsing and commands
│   ├── config.c / config.h   # ~/.config/OSLA/osla.conf loading and creation
│   ├── license.c / license.h # template loading, placeholder replacement, aliases
│   ├── io.c / io.h           # file output, list/describe/search, error messages
│   ├── utils.c / utils.h     # directory creation, string helpers
│   ├── paths.h               # data directory (OSLA_DATADIR or compiled default)
│   └── version.h             # version string
├── licenses/                 # license templates (*.txt)
├── descriptions/             # license descriptions (*.desc)
├── config/osla.conf          # example config installed by `make install`
├── tests/run.sh              # smoke tests used by `make test` and CI
└── Makefile
```

## Adding a license

1. Add `licenses/<name>.txt`. Use any of the placeholders above for the year and holder.
2. Add `descriptions/<name>.desc` (the tests check every license has one).
3. Optionally add an alias to `alias_map` in `src/license.c`.

## License

MIT — see [LICENSE](LICENSE).

## Contributing

Bug fixes and suggestions are welcome — open an issue or a pull request.

## Acknowledgments

This project follows the UNIX philosophy of small, modular, and composable tools.
License texts were taken from:
* https://opensource.org/license/bsd-2-clause
* https://opensource.org/license/bsd-3-clause
* https://choosealicense.com/licenses/
* https://choosealicense.com/non-software/
