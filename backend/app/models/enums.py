import enum


class PartCategory(str, enum.Enum):
    CPU = "CPU"
    MOTHERBOARD = "Motherboard"
    COOLER = "Cooler"
    RAM = "RAM"
    GPU = "GPU"
    STORAGE = "Storage"
    PSU = "PSU"
    CASE = "Case"
    FAN = "Fan"
    MONITOR = "Monitor"
    KEYBOARD = "Keyboard"
    MOUSE = "Mouse"
    HEADPHONES = "Headphones"
    SPEAKERS = "Speakers"
    WEBCAM = "Webcam"
    UPS = "UPS"
    OS = "OS"
    MOUSEPAD = "Mousepad"
    MICROPHONE = "Microphone"
    MONITOR_ARM = "Monitor Arm"


class UserRole(str, enum.Enum):
    GUEST = "GUEST"
    BUILDER = "BUILDER"
    CREATOR = "CREATOR"
    VENDOR = "VENDOR"
    ADMIN = "ADMIN"


class BuildMode(str, enum.Enum):
    AI = "AI"
    MANUAL = "MANUAL"


class CompatibilityStatus(str, enum.Enum):
    VALID = "VALID"
    WARNING = "WARNING"
    ERROR = "ERROR"
