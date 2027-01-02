#ifndef LOCALSEND_IOS_BRIDGE_H
#define LOCALSEND_IOS_BRIDGE_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Returns the native bridge ABI version.
uint32_t localsend_ios_bridge_abi_version(void);

/// Generates a new LocalSend device identity.
///
/// Returns a JSON string containing the certificate,
/// private key and fingerprint.
///
/// Returns NULL if generation fails.
char *localsend_ios_generate_identity(void);

/// Releases a string returned by this bridge.
///
/// Pass only a pointer returned by this bridge.
/// Do not release the same pointer more than once.
void localsend_ios_bridge_string_free(char *value);

#ifdef __cplusplus
}
#endif

#endif /* LOCALSEND_IOS_BRIDGE_H */
