'''
Used to generate SSAO kernel sample vectors

The output of this script shall be placed in Milky_SSAO_Kernel.cginc
'''


import math

# Max rotation in degrees a vector may rotate away from UP (+Z).
# MAX_THETA = 90 -> A hemisphere kernel
# MAX_THETA = 75 -> Avoids grazing self-occlusion
MAX_THETA = 75.0

# Number of samples / vectors to make
N_VECS = 64

GOLDEN_RATIO_CONJUGATE = 0.6180339887498949


def halton(index, base):
    f = 1.0
    r = 0.0
    i = index
    while i > 0:
        f /= base
        r += f * (i % base)
        i //= base
    return r


def lerp(a, b, ratio):
    return a + ratio * (b - a)


def generate_kernel():
    """
    Progressive low-discrepancy hemisphere kernel (Golden-angle azimuth + Halton(2, 3) elevation/radius).
    Any prefix 0..N-1 (e.g., 8, 16, 32, 64) uniformly covers the full spherical cap and radial range [0.1, 1.0].
    """
    cos_min = math.cos(math.radians(MAX_THETA))

    print("// Progressive Golden-Angle / Halton(2, 3) hemisphere kernel, MAX_THETA = 75 deg")
    print("static const float3 kernel[KERNEL_SIZE] = {")
    for i in range(N_VECS):
        phi = 2.0 * math.pi * ((i * GOLDEN_RATIO_CONJUGATE) % 1.0)
        cos_theta = lerp(cos_min, 1.0, halton(i + 1, 2))
        sin_theta = math.sqrt(max(0.0, 1.0 - cos_theta * cos_theta))

        u = halton(i + 1, 3)
        scale = lerp(0.1, 1.0, u * u)

        x = sin_theta * math.cos(phi) * scale
        y = sin_theta * math.sin(phi) * scale
        z = cos_theta * scale
        print(f"    float3({x:.8f}, {y:.8f}, {z:.8f}),")
    print("};")


if __name__ == "__main__":
    generate_kernel()