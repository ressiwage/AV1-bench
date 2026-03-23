# тестирование декодеров
## подготовка окружения
### dav1d
```sh
git clone https://code.videolan.org/videolan/dav1d
cd dav1d && mkdir build && cd build

# Отключить nasm — это отключает ВСЕ asm/SIMD
meson setup .. \
  -Denable_asm=false \
  -Denable_avx512=false \
  --buildtype=release

ninja
```

### rav1d
```sh
git clone https://github.com/memorysafety/rav1d
cd rav1d

# Собрать без asm-фич
cargo build --release --no-default-features

# Или явно через features если есть asm feature flag
cargo build --release --no-default-features --features=bitdepth_8,bitdepth_16
```

### libaom
```sh
git clone https://aomedia.googlesource.com/aom
cd aom && mkdir build && cd build

cmake .. \
  -DAOM_TARGET_CPU=generic \
  -DENABLE_NASM=0 \
  -DAOM_RTCD_FLAGS="--disable-avx2 --disable-avx --disable-sse4_1 --disable-sse2 --disable-mmx" \
  -DCMAKE_BUILD_TYPE=Release

make -j$(nproc)
```

### тестовое видео
скачайте видео fast & furious 8 и обрежьте его до первых тридцати минут. Далее переименуйте его в input.mp4 и транскодируйте в AV1 следующей командой:
```sh
ffmpeg -i input.mp4 -c:v libaom-av1 -crf 30 -b:v 0 output.ivf
# или, если у вас установлена cuda версия и имеется видеокарта NVIDIA,
ffmpeg -i input.mp4 -c:v av1_nvenc -crf 30 -b:v 0 output.ivf
```

## тестирование
выполните скрипт bench.sh

## вывод
```sh
cat: test.ivf: No such file or directory
Benchmark 1: ./dav1d/build/tools/dav1d -i output.ivf -o /dev/null --threads 1
  Time (mean ± σ):     376.291 s ±  1.588 s    [User: 360.735 s, System: 0.507 s]
  Range (min … max):   374.877 s … 378.009 s    3 runs
 
Benchmark 2: ./rav1d/target/release/dav1d -i output.ivf -o /dev/null --threads 1
 ⠙ Initial time measurement       ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ ETA 00:00:00
  Time (mean ± σ):     556.218 s ±  0.414 s    [User: 534.662 s, System: 0.492 s]
  Range (min … max):   555.763 s … 556.572 s    3 runs
 
Benchmark 3: ./aom/build/aomdec output.ivf --output=/dev/null
 ⠸ Initial time measurement       ░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░░ ETA 00:00:00
 ⠦ Current estimate: 679.788 s    ████████████████████████████████████████████████░░░░░░░░░░░░░░░░░░░░░░░░ ETA 50197423906d 19:05:15
 ⠴ Current estimate: 679.788 s    █████████████████████████████████████████████░░░░░░░░░░░░░░░░░░░░░░░ ETA 213503982334601d 07:00:15
  Time (mean ± σ):     683.332 s ±  6.372 s    [User: 658.492 s, System: 0.914 s]
  Range (min … max):   678.081 s … 690.421 s    3 runs
 
Summary
  ./dav1d/build/tools/dav1d -i output.ivf -o /dev/null --threads 1 ran
    1.48 ± 0.01 times faster than ./rav1d/target/release/dav1d -i output.ivf -o /dev/null --threads 1
    1.82 ± 0.02 times faster than ./aom/build/aomdec output.ivf --output=/dev/null
```