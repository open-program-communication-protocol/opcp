# Profile: Desktop

> [!WARNING]
> Draft. Anything may change.

This profile covers Linux, macOS and Windows. Its base binding is [HTTP over Unix socket](../bindings/http-unix.md). The common rules apply on every platform; each platform section fills what they leave to it. The Linux section is complete. The macOS and Windows sections are incomplete: they state what is decided for those platforms and do not yet define everything that the common rules and the core leave to them.

## Common rules

### Directory
- Each platform section defines the OPCP directory, written `<opcp>`. The directory of a program is `<opcp>/<id>`.
- Paths in this profile are written with one separator between elements and none at the end.
- Before using one of these directories, a party checks that it is a directory and not a symbolic link, that it is owned by the user, and that its mode grants no write permission to group or others. Otherwise the party neither publishes nor discovers through it.
- A party builds a path from a program identifier or an instance identifier only when it has the syntax that this profile defines for it; a destination whose identifiers do not have it has no live instances, manifest or entry in the native registry.
- A party that publishes and does not find one of these directories creates it, accessible only to the user. A party that discovers and does not find them finds no instances.

### Instances
- An instance identifier is 8 characters from `a` to `z` and `2` to `7` (lowercase base32), chosen at random by the instance.
- The transport address of an instance is `<opcp>/<id>/<instance>`. An instance does not publish when `<opcp>/<id>/.<instance>` exceeds the limit of the platform.
- An instance publishes in this order: it binds a socket to `.<instance>` in the directory of its program, listens on it, and renames it to `<instance>` without replacing an existing entry, as its platform section states. When binding fails because `.<instance>` exists, or an entry `<instance>` exists, it removes its temporary entry, if any, and chooses another identifier.
- An instance that fails to publish removes its temporary entry. An instance removes its socket before closing it.
- The live instances of a program are found by listing the entries of its directory whose names are instance identifiers. Other entries are ignored.
- The programs that have live instances are enumerated by listing the entries of `<opcp>` whose names are program identifiers of the platform, and keeping those with an instance to which a channel opens.

### Unlisted endpoints
- The transport address of an unlisted endpoint is `<opcp>/<id>/<instance>.<key>`, where `<instance>` is the identifier of its instance and `<key>` has the syntax of an instance identifier, chosen at random by the instance. An instance does not create an unlisted endpoint when `<opcp>/<id>/.<instance>.<key>` exceeds the limit of the platform.
- An instance creates an unlisted endpoint after publishing, in the same way as it publishes, including the steps of its platform section, with `.<instance>.<key>` as temporary entry and `<instance>.<key>` as transport address. When either entry exists, it chooses another key. It removes its unlisted endpoints before it removes its own socket.
- When no entry `<instance>` exists, any party MAY remove the entries `<instance>.<key>`.

### `OPCP_PARENT`
- An instance MAY set the environment variable `OPCP_PARENT` to the transport address of one of its unlisted endpoints in the processes it launches as parts of itself, and SHOULD remove `OPCP_PARENT`, whether set by it or inherited, from the other processes it launches, so that programs that are not parts of it do not reach it as the instance that launched them. A sender that launches a program during resolution removes `OPCP_PARENT` from the environment of that program. `OPCP_PARENT` designates the nearest instance that set it.
- A sender uses `OPCP_PARENT` only when its value is exactly `<opcp>/<id>/<instance>.<key>`, where `<opcp>` is the OPCP directory that the sender uses, `<id>` has the syntax of a program identifier of the platform, and `<instance>` and `<key>` have the syntax of an instance identifier. The check is on the value alone, and the checks of [Directory](#directory) apply to `<opcp>/<id>`. A sender ignores any other value.
- `OPCP_PARENT` designates that instance of that program, named through that endpoint, and is how a process learns the unlisted endpoint of the instance that launched it under [Resolution and activation](../core.md#resolution-and-activation). A sender MAY also offer that instance as a destination.

### Manifests
- A manifest is a file named `<id>.json` in an `opcp/manifests` directory under the data directories of the platform, searched in the order that the platform section states. The manifest in the first of those directories that has an entry named `<id>.json` applies. Manifests are enumerated by listing those directories in the same order. It is a JSON object in UTF-8 that follows I-JSON (RFC 7493). When it cannot be read, is not I-JSON, is invalid, or its `id` differs from the name of its file, the program has no manifest.

### Identity
- Each party obtains the user of the other from the socket, by the mechanism of its platform section.
- The program of a party is determined as follows:
  1. When the platform confines the process, the program is the one of its verified identity, such as the identifier of its sandbox or package, and unknown when the platform provides none. A program with a verified identity publishes, and creates unlisted endpoints, only in the directory of that identifier.
  2. Otherwise, for a receiver, the program is the one whose directory holds its socket. This also applies when the party cannot read the process.
  3. Otherwise, for a sender, the program is unknown. The receiver MAY distinguish senders whose program is unknown by the path of their executable. The path does not determine the program: any process of the user can run that executable, and an interpreter runs many programs.

### Launching
- A program that has a manifest is launched through its entry in the native registry without content.
- A program without a manifest is launched with content through its entry in the native registry, as the platform section states.
- A sender saves content to a file in the download directory that the platform section defines, without the checks of [Directory](#directory).
- The name of a saved file is `filename` when the item has it, and otherwise a name that the sender chooses. The sender replaces the control characters in it and the characters that the platform does not allow in a file name, removes the `.` characters at its start, and shortens it to the limit of the file system, keeping its extension. When nothing remains, the sender chooses the name. The name SHOULD end in an extension that the platform associates with its media type, since a program that has not adopted this specification infers the type from the extension; when it does not, the sender appends one, if the platform associates any.

### Security considerations
- On Linux, a process of the same user that the platform does not confine can present itself as a program in Flatpak.
- On Linux, this profile detects no confinement other than Flatpak. A process confined by another mechanism that lets it reach the OPCP directory is determined to be not confined.
- A process inherits `OPCP_PARENT` unless the process that launches it changes it. It reaches every process launched under the processes that an instance launched with it, including programs that are not parts of that instance.
- The download directory is chosen by the user, and other users or confined programs may be able to write in it. After a saved file is created, it can be replaced or modified by anyone who can write in that directory.
- A sender that ends while saving leaves its temporary file, whose name starts with `.`, in the download directory.
- A program in Flatpak reads the OPCP directory, as discovery requires. It learns which programs have live instances, how many, and the transport addresses of their unlisted endpoints.
- A program that can write in the data directories of the user can install a manifest for any program, and so change what senders offer for it and whether they wait for its instance when they launch it, as it can change a desktop entry.

## Linux

### Directory and limits
- The OPCP directory is `$XDG_RUNTIME_DIR/opcp` when `$XDG_RUNTIME_DIR` is set to an absolute path that names a directory owned by the user with mode 0700. Otherwise, a party neither publishes nor discovers.
- A path in the OPCP directory is at most 107 bytes.
- Before renaming its socket, an instance sets the sticky bit on the temporary entry, by its path. The sticky bit exempts the socket from the periodic clean-up that the XDG Base Directory Specification allows in that directory.
- An instance moves its socket from the temporary entry to the transport address in one step that fails when an entry with that name exists, with `renameat2()` and `RENAME_NOREPLACE`, or with `link()` followed by removing the temporary entry. When one fails because the file system does not support it, which `renameat2()` indicates with `EINVAL` and `link()` with `EPERM`, the party uses the other.
- When opening a channel to a transport address fails with `ECONNREFUSED`, its endpoint has ended, and any party MAY remove the entry at that address. This does not apply to temporary entries.
- The order in which instances started is the order of the modification times of their sockets, compared with the full resolution of the file system (`st_mtim`), and then of their identifiers.

### Programs and manifests
- The identifier of a program is its desktop file ID without the `.desktop` suffix (Desktop Entry Specification). It consists of non-empty elements of `A` to `Z`, `a` to `z`, `0` to `9`, `_` and `-`, separated by `.`. A desktop entry whose desktop file ID, without the suffix, does not have this syntax is not in the native registry. Identifiers are compared byte by byte. A program without a desktop entry uses an identifier with the same syntax, in reverse domain notation.
- The native registry is the set of desktop entries of type `Application` that are not `Hidden`, located and chosen by precedence as the Desktop Entry Specification describes. An entry that is not `Hidden` and whose `TryExec` key names a file that does not exist or is not executable, looked up in `$PATH` when the name has no `/`, is skipped, and the next entry with the same desktop file ID in order of precedence is considered instead. The name of a program is the localized `Name` key of its desktop entry.
- The programs in the native registry are enumerated from the desktop entries in the `applications` directory under `$XDG_DATA_HOME` and under each directory of `$XDG_DATA_DIRS`, with their desktop file IDs and precedence. `NoDisplay`, `OnlyShowIn` and `NotShowIn` do not remove a program from the native registry. The media ranges that an entry declares are the entries of its `MimeType` key, and `text/uri-list` when one of them is `x-scheme-handler/<scheme>`.
- Manifests are searched under `$XDG_DATA_HOME` and then under each directory of `$XDG_DATA_DIRS`, in order.

### Identity
- The user and the process of the other party come from `SO_PEERCRED`. A process ID of 0 means that the process is in another PID namespace, and the party cannot read it.
- Where the kernel provides `SO_PEERPIDFD`, a party that reads `/proc/<pid>` checks afterwards through the pidfd that the process has not exited. Otherwise, it cannot read the process.
- In this profile, Flatpak is the only confinement on Linux. A process is in Flatpak when `/proc/<pid>/root/.flatpak-info` exists; a party that cannot determine whether it exists cannot read the process. Its verified identity is the `name` key of the `[Application]` group of that file. Without that group, the process is confined and its program is unknown.
- Where the kernel does not provide `SO_PEERPIDFD`, a receiver cannot tell a sender in Flatpak from a sender that the platform does not confine: the program of both is unknown.
- A receiver determines that a sender is not confined when it can read the process of the sender and the process is not in Flatpak.

### Launching
- A sender does not expand the `Exec` key of a desktop entry whose `Terminal` key is `true`.
- A program with a manifest is launched as the Desktop Entry Specification describes: with `Activate` when it is `DBusActivatable`, and otherwise with its `Exec` key expanded with no files or URLs.
- A program without a manifest is launched with content when each content item meets one of these conditions, and the program can take it: through `Open` when it is `DBusActivatable`, and otherwise through a field code of its `Exec` key:
  - It has a `location` with the `file` scheme and no bytes, and its `media_type` matches an entry of the `MimeType` key of the desktop entry. The path is passed through `%f`, `%F`, `%u` or `%U`.
  - It has a `location` with another scheme and no bytes, and its `media_type` matches an entry of `MimeType`. The URI is passed through `%u` or `%U`.
  - It has the media type `text/uri-list`, and `MimeType` contains `x-scheme-handler/<scheme>` for the scheme of each URI in its `text`. The URIs are passed through `%u` or `%U`.
- Matching against `MimeType` includes the extension of [Media types](#media-types).
- The launch follows the Desktop Entry Specification, with one launch per path or URI for `%f` and `%u`.
- The download directory is the value of `XDG_DOWNLOAD_DIR` in `$XDG_CONFIG_HOME/user-dirs.dirs`, or in `$HOME/.config/user-dirs.dirs` when `$XDG_CONFIG_HOME` is not set to an absolute path, from a line `XDG_DOWNLOAD_DIR="<path>"`, where `<path>` is in double quotes and is either an absolute path or `$HOME` optionally followed by `/` and a relative path, with `$HOME` replaced by the home directory. A value in any other form is ignored, and with several lines the last one that is not ignored applies. When the file or the key is absent, the value is ignored, or it is not an existing directory, it is `$HOME`.
- The extensions associated with a media type are those of its glob patterns of the form `*.<extension>` in shared-mime-info.
- A sender saves a file without execute permission. It creates it with `O_CREAT` and `O_EXCL` under a temporary name that starts with `.`, writes it, and moves it to its name in the same way as an instance moves its socket. On failure it removes the temporary entry.

### Offering
- Among the programs without a manifest and without live instances that a sender offers under [Offering receivers](../core.md#offering-receivers), those whose desktop entries have the same localized `Name` in the same locale and the same `Exec` key, compared byte by byte, and the same value of `DBusActivatable`, `false` when absent, SHOULD be offered as one, so that a program installed with several desktop entries is offered once: the first, in byte order of desktop file ID, among those whose `NoDisplay` is not `true`, or among all of them when every one has it.

### Media types
- Matching is extended with the hierarchy of shared-mime-info: its explicit subclasses, the subclassing of every `text/*` type from `text/plain`, and its aliases, which are replaced by their canonical types in the media type and in the range before matching.

### Flatpak
- A program in Flatpak has the permissions `--filesystem=xdg-run/opcp:ro` and `--filesystem=xdg-run/opcp/<id>:create`, where `<id>` is its application ID.

## macOS

### Directory and limits
- The OPCP directory is `~/.opcp`.
- A path in the OPCP directory is at most 103 bytes.
- Program identifiers are compared without regard to case.

### Programs
- The identifier of a program is its bundle identifier (`CFBundleIdentifier`).
- A program in the App Sandbox cannot connect to Unix sockets outside its container, so it neither publishes nor sends. It can be launched with content through Launch Services.

### Identity
- The user of the other party comes from `LOCAL_PEERCRED`.

### Media types
- Matching is extended with the conformance hierarchy of Uniform Type Identifiers.

## Windows

### Directory and limits
- A path in the OPCP directory is at most 107 bytes.
- Program identifiers are compared without regard to case.
- The base binding provides no handles on Windows.

### Programs
- The identifier of a packaged program is its Application User Model ID, and it is its verified identity (`GetApplicationUserModelId`).
