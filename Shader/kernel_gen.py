import numpy as np
from numpy import random

MAX_THETA = 75
N_VECS    = 64
UP_VEC = np.array([0, 0, 1])

def rotation_matrix_3d_x(theta):
    c, s = np.cos(theta), np.sin(theta)
    return np.array([[1, 0, 0], 
                     [0, c, -s], 
                     [0, s, c]])

def rotation_matrix_3d_y(theta):
    c, s = np.cos(theta), np.sin(theta)
    return np.array([[c, 0, s], 
                     [0, 1, 0], 
                     [-s, 0, c]])

def rotation_matrix_3d_z(theta):
    c, s = np.cos(theta), np.sin(theta)
    return np.array([[c, -s, 0], 
                     [s, c, 0], 
                     [0, 0, 1]])

def lerp( a,  b,  ratio):
    return a + ratio * (b - a)




def generate_kernel():
    max_rad = MAX_THETA * (3.14 / 180)

    for i in range(N_VECS):
        theta = ((random.rand() - 0.5) * 2 * max_rad)
        vec = UP_VEC
        vec = rotation_matrix_3d_x(theta).dot(vec)
        theta = ((random.rand() - 0.5) * 2 * max_rad)
        vec = rotation_matrix_3d_y(theta).dot(vec)

        scale = i / N_VECS
        scale = lerp(0.1, 1, scale * scale)
        vec *= scale

        print("{" + str(vec[0]), vec[1], vec[2], "},", sep=',')


generate_kernel()