# unity-demo

Minimal Unity project for Yousef Android: a cube, a camera and a ground plane, built to an Android APK.

The scene is generated at build time by `Assets/Editor/BuildScript.cs`, so no scene YAML is committed.

## Requirements

- Unity Editor **6000.7.1f1**
- Editor modules:
  - `android` (Android Build Support)
  - `android-sdk-ndk-tools` (Android SDK & NDK Tools, 1.05 GB download)
  - `android-open-jdk-17.0.21.1+2` (OpenJDK)
- A machine with **8 GB RAM or more** (Unity's documented minimum) and ~20 GB free disk.
- An activated Unity license on that machine: Personal activates through the Unity Hub, or headlessly with the Unity CLI:

```bash
unity auth login                      # device-code sign-in
unity license activate --personal --accept-eula
```

The license file is bound to that machine (`Legacy.MachineBinding1`), so it cannot be copied to CI.

Install editor + modules headlessly:

```bash
unity install 6000.7.1f1 -y
unity install-modules --editor-version 6000.7.1f1 -m android android-sdk-ndk-tools android-open-jdk-17.0.21.1+2 --accept-eula -y
```

## Build

```bash
./build.sh                 # finds the Hub install, or:
UNITY=/path/to/Unity ./build.sh
```

Equivalent one-liner:

```bash
Unity -batchmode -nographics -quit -logFile - -projectPath . \
  -executeMethod BuildScript.PerformBuild -buildTarget Android
```

Output: `build/unity-demo.apk` (ARMv7 + ARM64, package `com.yousefandroid.unitydemo`).

### Small containers

- Unity needs `/dev/shm` larger than 1 GB. `build.sh` mounts a 2 GB tmpfs with `unshare -r -m` when `/dev/shm` is smaller.
- The Editor and its IL Post Processor need more than 128 inotify instances (`/proc/sys/fs/inotify/max_user_instances`). If that limit is low, compilation fails with `The configured user limit (128) on the number of inotify instances has been reached` and the build stops at `Scripts have compiler errors`. Raise it on the host:

```bash
sudo sysctl -w fs.inotify.max_user_instances=1024
```

## CI

`.github/workflows/build.yml` runs GameCI on `workflow_dispatch`. It needs a **Unity Pro serial** in the repo secrets (`UNITY_SERIAL`, `UNITY_EMAIL`, `UNITY_PASSWORD`); Unity Personal cannot be activated on a CI runner.
