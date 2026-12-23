# orion-storage

Persistence and data-folder layer for Orion. Owns canvas file layout, encoding and decoding, file locks and transactions (`runWithLock`, `runTransaction`, `runEdit`), the SQLite read index, backups, focus state, append-only canvas logs, image media storage, migrations, runtime files, and settings. Depends on `orion-common` and `orion-canvas`.
