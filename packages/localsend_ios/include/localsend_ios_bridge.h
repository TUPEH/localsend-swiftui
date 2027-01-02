#ifndef LOCALSEND_IOS_BRIDGE_H
#define LOCALSEND_IOS_BRIDGE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Native identity returned by the Rust bridge.
///
/// All string fields are UTF-8 and NUL-terminated.
/// The bridge owns these buffers until they are released
/// with localsend_ios_identity_free().
typedef struct LocalSendIdentity {
    char *certificate_pem;
    char *private_key_pem;
    char *fingerprint;
} LocalSendIdentity;

/// Returns the native bridge ABI version.
uint32_t localsend_ios_bridge_abi_version(void);

/// Generates a new LocalSend device identity.
///
/// On success, returns a pointer to a bridge-owned identity.
/// On failure, returns NULL.
///
/// The returned identity must be released exactly once
/// with localsend_ios_identity_free().
LocalSendIdentity *localsend_ios_generate_identity(void);

/// Securely releases an identity returned by this bridge.
///
/// Accepts NULL. Do not pass arbitrary pointers or release
/// the same identity more than once.
void localsend_ios_identity_free(LocalSendIdentity *identity);

#ifdef __cplusplus
}
#endif

#endif /* LOCALSEND_IOS_BRIDGE_H */
