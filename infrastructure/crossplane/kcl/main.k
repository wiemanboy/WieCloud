import resources.app
import resources.backup
import resources.cnpg
import resources.s3

params = option("params")

if params.oxr.kind == "App":
    _items = app.compose(params)

if params.oxr.kind == "Backup":
    _items = backup.compose(params)

if params.oxr.kind == "CNPG":
    _items = cnpg.compose(params)

if params.oxr.kind == "S3":
    _items = s3.compose(params)

items = _items
