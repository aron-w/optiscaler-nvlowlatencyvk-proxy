#include <windows.h>

static void load_optiscaler_next_to_proxy(HINSTANCE self) {
    wchar_t path[MAX_PATH];
    DWORD len = GetModuleFileNameW(self, path, MAX_PATH);

    if (len > 0 && len < MAX_PATH) {
        for (DWORD i = len; i > 0; --i) {
            if (path[i - 1] == L'\\' || path[i - 1] == L'/') {
                path[i] = L'\0';
                break;
            }
        }

        lstrcatW(path, L"OptiScaler.dll");
        if (LoadLibraryW(path) != NULL) {
            return;
        }
    }

    LoadLibraryW(L"OptiScaler.dll");
}

BOOL WINAPI DllMain(HINSTANCE self, DWORD reason, LPVOID reserved) {
    (void)reserved;

    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(self);
        load_optiscaler_next_to_proxy(self);
    }

    return TRUE;
}
