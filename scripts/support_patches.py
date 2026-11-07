# specify .core file patches here
def core_test_patch(core_text: str) -> str:
    return core_text

def core_none_patch(core_text: str) -> str:
    return core_text

# .core patch dict
core_patches = { "test": core_test_patch, "none": core_none_patch }

# specify .tcl file patches here
def tcl_test_patch(core_text: str) -> str:
    return core_text

def tcl_none_patch(core_text: str) -> str:
    return core_text

# .core patch dict
tcl_patches = { "test": tcl_test_patch, "none": tcl_none_patch }