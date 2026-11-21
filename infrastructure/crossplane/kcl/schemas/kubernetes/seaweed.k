schema Master:
    replicas: int
    resources?: Resources

schema Volume:
    replicas: int
    storage: str
    resources?: Resources

schema Filer:
    replicas: int
    storage: str
    resources?: Resources
