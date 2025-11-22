#ifndef SANDBOX_H
#define SANDBOX_H

#include "../kernel.h"
#include "../bsd/bsd.h"

#define MAX_SANDBOX_RULES 128
#define MAX_SANDBOXED_PROCESSES 64

typedef struct sandbox_profile {
    char name[64];
    bool allow_filesystem_read;
    bool allow_filesystem_write;
    bool allow_network;
    bool allow_process_creation;
    char allowed_paths[32][256];
    u_int32_t allowed_path_count;
} sandbox_profile_t;

typedef struct sandboxed_process {
    pid_t pid;
    sandbox_profile_t* profile;
} sandboxed_process_t;

int sandbox_init(void);
int sandbox_create_profile(const char* name, sandbox_profile_t* profile);
int sandbox_apply_to_process(pid_t pid, sandbox_profile_t* profile);
bool sandbox_is_process_sandboxed(pid_t pid);
int sandbox_check_access(pid_t pid, const char* path, bool write);
int sandbox_check_network(pid_t pid);
int sandbox_check_process_creation(pid_t pid);

#endif

