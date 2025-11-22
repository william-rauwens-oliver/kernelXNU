#ifndef FIREWALL_H
#define FIREWALL_H

#include "../kernel.h"

#define MAX_FIREWALL_RULES 64

typedef enum {
    FIREWALL_ACTION_ALLOW,
    FIREWALL_ACTION_DENY,
    FIREWALL_ACTION_ASK
} firewall_action_t;

typedef struct firewall_rule {
    u_int32_t source_ip;
    u_int32_t dest_ip;
    u_int16_t source_port;
    u_int16_t dest_port;
    u_int8_t protocol;
    firewall_action_t action;
    bool enabled;
} firewall_rule_t;

int firewall_init(void);
int firewall_add_rule(const firewall_rule_t* rule);
int firewall_check_connection(u_int32_t src_ip, u_int32_t dst_ip, u_int16_t src_port, u_int16_t dst_port, u_int8_t protocol);
int firewall_enable(void);
int firewall_disable(void);
bool firewall_is_enabled(void);

#endif

