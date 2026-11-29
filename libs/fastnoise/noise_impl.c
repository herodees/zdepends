#define FNL_IMPL
#include "FastNoiseLite.h"

float zd_noise2(int seed, float frequency, float x, float y)
{
    fnl_state state = fnlCreateState();
    state.seed = seed;
    state.frequency = frequency;
    return fnlGetNoise2D(&state, x, y);
}
