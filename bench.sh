cat test.ivf > /dev/null

hyperfine \
  --warmup 1 \
  --runs 3 \
  --export-json results.json \
  './dav1d/build/tools/dav1d -i output.ivf -o /dev/null --threads 1' \
  './rav1d/target/release/dav1d -i output.ivf -o /dev/null --threads 1' \
  './aom/build/aomdec output.ivf --output=/dev/null' 
