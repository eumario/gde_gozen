#include "data_stream.hpp"

int DataStream::read_buffer_packet(void* opaque, uint8_t* buffer, int buffer_size) {
	DataStream* ds = (DataStream*)(opaque);
	if (!ds->has_read)
	{
		ds->has_read = true;
	}
	PackedByteArray data = ds->call_internal_read_data(buffer_size);
	if (data.size() == 0)
	{
		return AVERROR_EOF;
	}
	memcpy(buffer, data.ptr(), data.size());
	return (int)data.size();
}

PackedByteArray DataStream::call_internal_read_data(int size)
{
	PackedByteArray data;
	GDVIRTUAL_CALL(_read_data, size, data);
	return data;
}

void DataStream::set_buffer_size(int size)
{
	if (has_read)
	{
		UtilityFunctions::push_warning("Attempting to modify buffer_size after first call.");
	}
	buffer_size = size;
}

int DataStream::get_buffer_size()
{
	return buffer_size;
}

void DataStream::set_is_ready(bool val)
{
	is_ready = val;
}

bool DataStream::get_is_ready()
{
	return is_ready;
}

PackedByteArray DataStream::_read_data(int size)
{
	PackedByteArray empty;
	UtilityFunctions::push_error("This function must be overridden in order to do anything.");
	return empty;
}

void DataStream::_bind_methods()
{
	ClassDB::bind_method(D_METHOD("get_buffer_size"), &DataStream::get_buffer_size);
	ClassDB::bind_method(D_METHOD("set_buffer_size", "size"), &DataStream::set_buffer_size);
	ADD_PROPERTY(PropertyInfo(Variant::INT, "buffer_size"), "set_buffer_size", "get_buffer_size");

	ClassDB::bind_method(D_METHOD("get_is_ready"), &DataStream::get_is_ready);
	ClassDB::bind_method(D_METHOD("set_is_ready", "ready"), &DataStream::set_is_ready);
	ADD_PROPERTY(PropertyInfo(Variant::BOOL, "is_ready"), "set_is_ready", "get_is_ready");

	GDVIRTUAL_BIND(_read_data, "buffer_size");
}