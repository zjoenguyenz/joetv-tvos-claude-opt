"""Write project-shots-base.yml: project.yml minus KSPlayer/FFmpegKit.

KSPlayer's prebuilt xcframework has no tvOS Simulator slice, so the
screenshot build drops the two FFmpeg packages and swaps the one file
that imports KSPlayer for shots/stubs/JoeKSPlayerStub.swift.
Everything else in project.yml is kept byte for byte.
"""
import re

src = open("project.yml", encoding="utf-8").read()
out = src

# packages: drop the KSPlayer and FFmpegKit blocks (key + url + version)
for pkg in ("KSPlayer", "FFmpegKit"):
    pat = re.compile(r"^  %s:\n    url: [^\n]+\n    exactVersion: [^\n]+\n" % pkg, re.M)
    out, n = pat.subn("", out)
    assert n == 1, pkg
    dep = "      - package: %s\n" % pkg
    assert out.count(dep) == 1, dep
    out = out.replace(dep, "")

old = "      - JoeTV/JoeKSPlayerView.swift\n"
assert out.count(old) == 1
out = out.replace(old, "      - shots/stubs/JoeKSPlayerStub.swift\n")

open("project-shots-base.yml", "w", encoding="utf-8").write(out)
print("project-shots-base.yml written")
