import os
import struct
import hashlib

def collect_project_files():
    included_files = []
    included_files.append(('project.godot', 'res://project.godot'))

    if os.path.exists('.godot'):
        for root, _, files in os.walk('.godot'):
            for f in files:
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
    
    for root, _, files in os.walk('scenes'):
        for f in files:
            if f.endswith(('.tscn', '.scn')):
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
                
    for root, _, files in os.walk('scripts'):
        for f in files:
            if f.endswith('.gd'):
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
                
    for root, _, files in os.walk('shaders'):
        for f in files:
            if f.endswith('.gdshader'):
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
                
    for root, _, files in os.walk('assets'):
        for f in files:
            if f.endswith(('.png', '.hdr', '.ogg', '.mp3', '.wav', '.glb', '.gltf', '.bin', '.import', '.ttf', '.otf')):
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
                
    for root, _, files in os.walk('tests'):
        for f in files:
            if f.endswith('.gd'):
                p = os.path.join(root, f).replace('\\', '/')
                included_files.append((p, f'res://{p}'))
                
    return included_files

def build_pck(output_pck_path):
    files = collect_project_files()
    print(f"Packaging {len(files)} files into PCK...")
    
    header_data = bytearray()
    header_data.extend(b'GDPC')
    header_data.extend(struct.pack('<IIIII', 2, 4, 7, 1, 0))
    header_data.extend(struct.pack('<Q', 0))
    header_data.extend(b'\x00' * 64)
    header_data.extend(struct.pack('<I', len(files)))
    
    dir_entries = []
    dir_size = len(header_data)
    
    for local_path, res_path in files:
        res_bytes = res_path.encode('utf-8')
        plen = len(res_bytes)
        pad = (4 - (plen % 4)) % 4
        entry_len = 4 + plen + pad + 8 + 8 + 16 + 4
        dir_size += entry_len
        dir_entries.append((local_path, res_bytes, plen, pad))
        
    align_pad = (16 - (dir_size % 16)) % 16
    dir_size += align_pad
    
    current_data_offset = dir_size
    dir_binary = bytearray()
    data_binary = bytearray()
    
    for local_path, res_bytes, plen, pad in dir_entries:
        with open(local_path, 'rb') as f:
            file_bytes = f.read()
        fsize = len(file_bytes)
        fmd5 = hashlib.md5(file_bytes).digest()
        
        dir_binary.extend(struct.pack('<I', plen))
        dir_binary.extend(res_bytes)
        if pad > 0:
            dir_binary.extend(b'\x00' * pad)
        dir_binary.extend(struct.pack('<QQ', current_data_offset, fsize))
        dir_binary.extend(fmd5)
        dir_binary.extend(struct.pack('<I', 0))
        
        data_binary.extend(file_bytes)
        current_data_offset += fsize
        
    if align_pad > 0:
        dir_binary.extend(b'\x00' * align_pad)
        
    full_pck = header_data + dir_binary + data_binary
    with open(output_pck_path, 'wb') as f:
        f.write(full_pck)
    print(f"Created PCK: {output_pck_path} ({len(full_pck)/1024/1024:.2f} MB, {len(files)} files)")
    return full_pck

def package_mysterium_executable():
    # Use the preserved clean Godot export stub when available. Repacking an
    # already embedded executable can retain stale PE/PCK state across builds.
    source_exe = 'Archive/ENA_The_Quiet_Annex/THE_QUIET_ANNEX.exe' if os.path.exists('Archive/ENA_The_Quiet_Annex/THE_QUIET_ANNEX.exe') else ('mysteriumShore.exe' if os.path.exists('mysteriumShore.exe') else 'THE_FOG_SHORE.exe')
    with open(source_exe, 'rb') as f:
        exe_data = bytearray(f.read())
        
    pck_bytes = build_pck("mysteriumShore.pck")
    pck_len = len(pck_bytes) + 12
    aligned_raw_size = (pck_len + 511) & ~511
    
    e_lfanew = struct.unpack('<I', exe_data[60:64])[0]
    opt_size = struct.unpack('<H', exe_data[e_lfanew + 20 : e_lfanew + 22])[0]
    pck_sec_offset = e_lfanew + 24 + opt_size + (11 * 40)
    
    sec_name = exe_data[pck_sec_offset : pck_sec_offset + 8]
    assert sec_name.startswith(b'pck'), f"Unexpected section name: {sec_name}"
    
    vsize, vaddr, raw_size, raw_ptr = struct.unpack('<IIII', exe_data[pck_sec_offset + 8 : pck_sec_offset + 24])
    
    new_vsize = pck_len
    new_raw_size = aligned_raw_size
    exe_data[pck_sec_offset + 8 : pck_sec_offset + 12] = struct.pack('<I', new_vsize)
    exe_data[pck_sec_offset + 16 : pck_sec_offset + 20] = struct.pack('<I', new_raw_size)
    
    section_alignment = struct.unpack('<I', exe_data[e_lfanew + 24 + 32 : e_lfanew + 24 + 36])[0]
    new_size_of_image = (vaddr + new_vsize + section_alignment - 1) & ~(section_alignment - 1)
    exe_data[e_lfanew + 24 + 56 : e_lfanew + 24 + 60] = struct.pack('<I', new_size_of_image)
    
    base_exe = exe_data[:raw_ptr]
    footer = struct.pack('<QI', len(pck_bytes) + 12, 0x43504447)
    pck_payload = pck_bytes + footer
    
    pad_bytes = aligned_raw_size - len(pck_payload)
    if pad_bytes > 0:
        pck_payload += b'\x00' * pad_bytes
        
    final_exe = base_exe + pck_payload
    
    with open('mysteriumShore.exe', 'wb') as f:
        f.write(final_exe)
    print(f"Successfully created valid Windows PE: mysteriumShore.exe ({len(final_exe)/1024/1024:.2f} MB)")

if __name__ == '__main__':
    package_mysterium_executable()
