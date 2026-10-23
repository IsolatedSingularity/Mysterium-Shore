# Exact identities

- Reviewed input/local and verified initial remote HEAD: `66c0e5fe56c87f88c5e3bc7d3344f9fce81466d6`.
- Earlier correction parent: `50fc0e8d4e91becf0622268cc54cc12c5ed7292b`.
- Remote main verified at entry: `941703f7bee4075e1a87e4822162bc35ccc9bccb`.
- Presentation rollback commit: `954cc604801bc733e4e5f3e3e1f1df1d9b3b5beb`.
- Final implementation commit: `36d26d5d09d7c3bba7e6029cf18aa703be1d3991`.
- Branch: `codex/r5a-artistic-correction-20261023`.
- Input ancestry: 35 ahead / 0 behind main, two commits after correction parent.
- Implementation ancestry: 37 ahead / 0 behind main, four commits after correction parent.

The documentation commit containing this packet is a descendant of the implementation
commit. Its exact final local/remote HEAD and ancestry are reported in the chat and
`artifacts/r5a-final/publication.json` after the fast-forward push. This avoids a
self-referential commit hash inside its own content. `implementation-identity.json`
records all changed source paths and current runtime hashes; `evidence-hashes.json`
covers the published captures, measurements and clips.

Root checkout remained on `b89caed071549b9dfa11ed9072eae7a78c07afd7`.
Installed producing source remains `0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5`,
EXE SHA256 `747d315272d7d75715bf24bdcf08dba610527a24e983c33bb65363a8f30fa8ce`.
The root verifier passed again after the final tests. No export, installer, root
launcher replacement, main merge or EXE upload was performed.

Prior raw capture/diagnostic files and the unused Blender backups/intermediate GLBs
are preserved locally. Only final native/supplementary PNGs, compact120fps MP4s,
lossless game mixes, selected test logs and measurement records are published here.

Published JSON/plain-text evidence uses stable LF line endings; numerical content is unchanged. Original raw logs remain local, and the importer log is additionally archived losslessly as `evidence/import-final.txt.gz`. PNG/video/audio bytes are not normalized.
