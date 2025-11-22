#ifndef MACH_H
#define MACH_H

#include "../kernel.h"

typedef u_int32_t mach_port_t;
typedef u_int32_t task_t;
typedef u_int32_t thread_t;
typedef u_int32_t vm_address_t;
typedef u_int32_t vm_size_t;

#define THREAD_PRIORITY_LOW    0
#define THREAD_PRIORITY_NORMAL 5
#define THREAD_PRIORITY_HIGH   10

typedef enum {
    THREAD_STATE_NEW,
    THREAD_STATE_READY,
    THREAD_STATE_RUNNING,
    THREAD_STATE_BLOCKED,
    THREAD_STATE_TERMINATED
} thread_state_t;

typedef struct thread_struct {
    thread_t id;
    task_t task;
    void* stack;
    void* stack_top;
    thread_state_t state;
    u_int32_t priority;
    void (*entry_point)(void*);
    void* argument;
    struct thread_struct* next;
} thread_struct_t;

typedef struct task_struct {
    task_t id;
    vm_address_t address_space;
    thread_struct_t* threads;
    u_int32_t thread_count;
    struct task_struct* next;
} task_struct_t;

void mach_init(void);
task_t mach_task_create(void);
thread_struct_t* mach_thread_create(task_t task, void (*entry)(void*), void* arg);
void mach_thread_start(thread_struct_t* thread);
void mach_thread_yield(void);
void mach_thread_exit(void);

typedef struct {
    u_int32_t msg_id;
    void* data;
    size_t data_size;
} mach_msg_t;

mach_port_t mach_port_allocate(task_t task);
int mach_msg_send(mach_port_t port, mach_msg_t* msg);
int mach_msg_receive(mach_port_t port, mach_msg_t* msg);

vm_address_t mach_vm_allocate(task_t task, vm_size_t size);
int mach_vm_deallocate(task_t task, vm_address_t address, vm_size_t size);

#endif

