# Native codec libraries

[NativeCodecs.props](NativeCodecs.props) is the shared inventory of bundled codec
binaries. Paths are relative to this directory and identify a library, platform,
and architecture. Windows, Linux, and macOS prebuilts are checked in under each
library's `binaries/` directory. libjpeg-turbo remains a system dependency on
Linux and macOS.

## Ordinary builds and releases

Plugin and benchmark builds import [NativeCodecs.targets](NativeCodecs.targets),
which validates the inventory and copies the matching prebuilts beside the build
and publish output. Missing bundled libraries fail the build. Publishing does
not compile native codec sources or modify any checked-in binary.

The macOS universal publish task builds the plugin for both architectures, then
combines the plugin and native prebuilts in the ignored publish/release folders.
The macOS build and release scripts validate the architecture and minimum OS
version of every binary, including both slices of universal binaries. Native
compilation uses `MACOSX_DEPLOYMENT_TARGET=12.0` and explicit compiler/linker flags.

The Windows release script and NSIS installer validate the publish output against
the inventory. WSL builds relocate only the plugin sources, so they disable the
MSBuild copy with `CopyNativeCodecs=false` and copy the inventory on the Windows
side before assembling the release.

## Updating macOS native libraries

Use one of these tasks in the [src VS Code workspace](../src/.vscode/tasks.json):

- `update native libraries (macos-all)` — refresh both architectures.
- `update native libraries (osx-arm64)` — refresh Apple Silicon only.
- `update native libraries (osx-x64)` — refresh Intel only.

Or run from the repository root:

```sh
bash src/scripts/update-native-libs-macos.sh all
```

The update script requires Apple's Command Line Tools. It compiles into ignored
`artifacts/native/<rid>/macos-12.0/` directories, validates every requested binary,
then replaces the corresponding prebuilts. Identical files are left untouched.
Review and commit the updated prebuilts together with relevant source changes.

Afterwards use the existing `publish (osx-arm64)`, `publish (osx-x64)`, or
`publish and release (macos-universal)` tasks. These tasks consume the prebuilts;
they never invoke the update workflow. No checked-in universal copy is needed.

## Updating Linux native libraries

Run [rebuild-linux-libs.sh](../src/scripts/wsl/rebuild-linux-libs.sh) inside the
Ubuntu 22.04 / glibc 2.35 environment, with `clang`, `clang++`, `make`, and
`libxml2-utils` installed. It uses the same inventory and ignored build directories
before replacing the Linux prebuilts. The [WSL setup script](../src/scripts/wsl/build-linux-x64-wsl-setup.cmd)
installs these prerequisites.
