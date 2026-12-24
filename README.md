# cache-output.sh

The script `cache-output.sh` is a wrapper around any command to cache its output.

It is useful when you have a command that takes a long time to run and have same output to STDOUT each time.

## Usage:

```bash
cache-output.sh <cache_dir> -- <command> [args...]
```

The digest of command and args will be calculated and use it as a filename for the cache file in `<cache_dir>` directory.

The cache folder will be created if not exists.

All cached commands will be logged in `log.txt` in the `<cache_dir>` directory.

## Example:

```bash
cache-output.sh ./target-build/long-run-cache -- pkg-config req1 req2 ...
```
