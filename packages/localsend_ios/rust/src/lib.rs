use std::ffi::{c_char, CString};
use std::panic::catch_unwind;
use std::ptr;

use localsend::crypto::cert::generate_self_signed;
use zeroize::{Zeroize, Zeroizing};

/// Generates a new LocalSend device identity.
///
/// Returns a JSON string containing:
/// - certificate_pem
/// - private_key_pem
/// - fingerprint
///
/// The returned string must be released with
/// localsend_ios_bridge_string_free().
///
/// Returns null if generation fails.
#[no_mangle]
pub extern "C" fn localsend_ios_generate_identity() -> *mut c_char {
    let result = catch_unwind(|| {
        let identity = generate_self_signed().ok()?;

        // Keep the private key in a zeroizing container.
        let private_key_pem = Zeroizing::new(identity.private_key_pem);

        // Serialize directly from a tuple to avoid creating an
        // intermediate serde_json::Value containing the private key.
        let serialized = Zeroizing::new(
            serde_json::to_string(&(
                identity.certificate_pem,
                &*private_key_pem,
                identity.fingerprint,
            ))
            .ok()?,
        );

        // CString owns a separate output buffer. That buffer is
        // cleared when the caller invokes bridge_string_free().
        CString::new(serialized.as_bytes())
            .ok()
            .map(CString::into_raw)
    });

    match result {
        Ok(Some(value)) => value,
        _ => ptr::null_mut(),
    }
}

/// Releases a string returned by this bridge.
///
/// The allocated bytes are zeroized before being freed.
///
/// # Safety
/// The pointer must be null or a pointer previously returned by
/// this bridge and not already released.
#[no_mangle]
pub unsafe extern "C" fn localsend_ios_bridge_string_free(
    value: *mut c_char,
) {
    if !value.is_null() {
        let c_string = unsafe { CString::from_raw(value) };
        let mut bytes = c_string.into_bytes_with_nul();
        bytes.zeroize();
    }
}

/// Returns the ABI version supported by this native bridge.
#[no_mangle]
pub extern "C" fn localsend_ios_bridge_abi_version() -> u32 {
    1
}