#define MINIAUDIO_IMPLEMENTATION
#include "miniaudio.h"
#include <stdlib.h>

/* Hide the platform-dependent engine struct behind an opaque pointer. */
ma_engine *zd_audio_create(void)
{
    ma_engine *engine = malloc(sizeof(*engine));
    if (engine == NULL) return NULL;
    if (ma_engine_init(NULL, engine) != MA_SUCCESS) {
        free(engine);
        return NULL;
    }
    return engine;
}

void zd_audio_destroy(ma_engine *engine)
{
    if (engine == NULL) return;
    ma_engine_uninit(engine);
    free(engine);
}

int zd_audio_play(ma_engine *engine, const char *path)
{
    return ma_engine_play_sound(engine, path, NULL);
}

int zd_audio_version(void)
{
    return MA_VERSION_MAJOR * 10000 + MA_VERSION_MINOR * 100 + MA_VERSION_REVISION;
}
