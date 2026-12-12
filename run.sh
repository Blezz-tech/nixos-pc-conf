find . -type f -not -path '*/.*' -not -name 'flake.lock' -not -name 'all_configs.txt' -exec head -n 99999 {} + > all_configs.txt
