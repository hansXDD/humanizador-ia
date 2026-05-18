import platform

_SYSTEM = platform.system()

def is_windows() -> bool:
    return _SYSTEM == "Windows"

def is_mac() -> bool:
    return _SYSTEM == "Darwin"

def is_linux() -> bool:
    return _SYSTEM == "Linux"

def get_os_name() -> str:
    return {"Windows": "windows", "Darwin": "mac", "Linux": "linux"}.get(_SYSTEM, "windows")
