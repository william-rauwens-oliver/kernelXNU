#ifndef BSD_H
#define BSD_H

#include "../kernel.h"
#include "../mach/mach.h"

typedef u_int32_t pid_t;
typedef u_int32_t uid_t;
typedef u_int32_t gid_t;
typedef u_int32_t mode_t;
typedef u_int64_t ino_t;
typedef u_int64_t off_t;

typedef struct proc {
    pid_t pid;
    pid_t ppid;
    task_t mach_task;
    uid_t uid;
    gid_t gid;
    char name[64];
    struct proc* next;
} proc_t;

typedef struct file {
    int fd;
    ino_t inode;
    off_t offset;
    mode_t mode;
    struct file* next;
} file_t;

typedef struct vnode {
    ino_t ino;
    mode_t mode;
    u_int32_t refcount;
    void* data;
    size_t size;
} vnode_t;

void bsd_init(void);
pid_t bsd_fork(void);
int bsd_execve(const char* path, char* const argv[], char* const envp[]);
pid_t bsd_getpid(void);
int bsd_open(const char* path, int flags);
int bsd_close(int fd);
ssize_t bsd_read(int fd, void* buf, size_t count);
ssize_t bsd_write(int fd, const void* buf, size_t count);
int bsd_mount(const char* source, const char* target, const char* fstype);
vnode_t* bsd_vnode_get(ino_t ino);
void bsd_vnode_put(vnode_t* vnode);

#endif

