# specify patches here
def test_patch(core_text: str) -> str:
    return core_text

def none_patch(core_text: str) -> str:
    return core_text

# patch dict
patches = { "test": test_patch, "none": none_patch }

def get_patches():
    return patches