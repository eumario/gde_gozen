#pragma once

#include "ffmpeg.hpp"
#include "ffmpeg_helpers.hpp"

#include <godot_cpp/variant/packed_byte_array.hpp>
#include <godot_cpp/core/gdvirtual.gen.inc>

using namespace godot;

class DataStream : public RefCounted {
	GDCLASS(DataStream, RefCounted);

	public:
		static int read_buffer_packet(void* opaque, uint8_t* buffer, int buffer_size);
		PackedByteArray call_internal_read_data(int size);
		int buffer_size = 4096;
		bool is_ready = false;
		bool has_read = false;
		void set_buffer_size(int size);
		int get_buffer_size();
		void set_is_ready(bool val);
		bool get_is_ready();
		virtual PackedByteArray _read_data(int size);

		GDVIRTUAL1R(PackedByteArray, _read_data, int);

	// private:
	// 	virtual void _read_data() {
	// 		ERR_FAIL_COND_MSG(false, "_read_data() must be overwritten to provide data to be used by FFmpeg!");
	// 	};
	
	protected:
		static void _bind_methods();
};