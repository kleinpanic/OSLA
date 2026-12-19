/* File: src/utils.c
 *
 * Implementation of utility functions.
 *
 * Includes functions for trimming strings and ensuring directory existence.
 */

#include "utils.h"
#include <sys/stat.h>
#include <errno.h>
#include <string.h>
#include <stdlib.h>

/* Ensures a directory exists, creating missing parent directories as
 * needed (like `mkdir -p`). Uses mkdir on POSIX systems.
 */
int ensure_directory_exists(const char *path) {
    struct stat st;
    if (stat(path, &st) == 0) {
        return S_ISDIR(st.st_mode) ? 0 : -1;
    }

    char buf[1024];
    size_t len = strlen(path);
    if (len == 0 || len >= sizeof(buf)) {
        return -1;
    }
    memcpy(buf, path, len + 1);

    /* Create each intermediate component in turn. */
    for (char *p = buf + 1; *p; p++) {
        if (*p == '/') {
            *p = '\0';
            if (mkdir(buf, 0755) != 0 && errno != EEXIST) {
                return -1;
            }
            *p = '/';
        }
    }
    // Create the final directory with permissions 0755
    if (mkdir(buf, 0755) != 0 && errno != EEXIST) {
        return -1;
    }
    return (stat(buf, &st) == 0 && S_ISDIR(st.st_mode)) ? 0 : -1;
}
