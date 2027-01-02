use std::ffi::{c_char, CString};
use std::panic::catch_unwind;
use std::ptr;

use localsend::crypto::cert::generate_self_signed;
use zeroize::{Zeroize, Zeroizing};

/// Must match LocalSendIdentity in localsend_ios_bridge.h.
#[repr(C)]
pub struct LocalSendIdentity {
    pub certificate_pem: *mut c_char,
    pub private_key_pem: *mut c_char,
    pub fingerprint: *mut c_char,
}

/// Returns the C ABI version implemented by this bridge.
#[no_mangle]
pub extern "C" fn localsend_ios_bridge_abi_version() -> u32 {
    1
}

/// Generates a new identity using the official LocalSend Core.
///
/// Returns a bridge-owned identity pointer on success,
/// or NULL if generation or string conversion fails.
#[no_mangle]
pub extern "C" fn localsend_ios_generate_identity() -> *mut LocalSendIdentity {
    let result = catch_unwind(|| {
        let identity = generate_self_signed().ok()?;

        // Keep the original private-key String zeroized on drop.
        let private_key_pem = Zeroizing::new(identity.private_key_pem);

        // CString owns each buffer until ownership is transferred below.
        let certificate = CString::new(identity.certificate_pem).ok()?;
        let fingerprint = CString::new(identity.fingerprint).ok()?;

        // Create the private-key buffer last, so no later
        // fallible string conversion can drop it without zeroization.
        let private_key = CString::new(private_key_pem.as_bytes()).ok()?;

        // Transfer ownership to the returned C-compatible structure.
        let bridge_identity = LocalSendIdentity {
            certificate_pem: certificate.into_raw(),
            private_key_pem: private_key.into_raw(),
            fingerprint: fingerprint.into_raw(),
        };

        Some(Box::into_raw(Box::new(bridge_identity)))
    });

    match result {
        Ok(Some(identity)) => identity,
        _ => ptr::null_mut(),
    }
}

/// Releases a bridge-owned identity.
///
/// The private-key buffer is zeroized before being freed.
/// Only pass a pointer returned by localsend_ios_generate_identity(),
/// and release it exactly once.
#[no_mangle]
pub unsafe extern "C" fn localsend_ios_identity_free(
    identity: *mut LocalSendIdentity,
) {
    if identity.is_null() {
        return;
    }

    // Reclaim the structure allocated by Box::into_raw.
    let identity = unsafe { Box::from_raw(identity) };

    // Zeroize the private-key buffer before releasing it.
    if !identity.private_key_pem.is_null() {
        let private_key = unsafe {
            CString::from_raw(identity.private_key_pem)
        };

        let mut private_key_bytes = private_key.into_bytes_with_nul();
        private_key_bytes.zeroize();
    }

    // Certificate and fingerprint are not secret.
    if !identity.certificate_pem.is_null() {
        drop(unsafe {
            CString::from_raw(identity.certificate_pem)
        });
    }

    if !identity.fingerprint.is_null() {
        drop(unsafe {
            CString::from_raw(identity.fingerprint)
        });
    }
}