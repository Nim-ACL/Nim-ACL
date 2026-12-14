#include <mpdecimal.h>
#include <stddef.h>
size_t mpdec_num_size(void) { return sizeof(mpd_t); }
size_t mpdec_num_align(void) { return _Alignof(mpd_t); }
size_t mpdec_num_data_offset(void) { return offsetof(mpd_t, data); }
size_t mpdec_context_size(void) { return sizeof(mpd_context_t); }
size_t mpdec_context_round_offset(void) { return offsetof(mpd_context_t, round); }
