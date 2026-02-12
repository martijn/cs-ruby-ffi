require "ffi"

module NativeLib
  extend FFI::Library

  LIB_EXT = FFI::Platform.mac? ? "dylib" : "so"
  ffi_lib File.expand_path("../build/NativeLib.#{LIB_EXT}", __dir__)

  attach_function :parameterize, [:pointer], :pointer
  attach_function :parameterize_batch, [:pointer, :int], :pointer
  attach_function :free_string, [:pointer], :void

  # Convert a single string to a URL slug via C# NativeAOT.
  def self.slug(string)
    input_ptr = FFI::MemoryPointer.from_string(string)
    result_ptr = parameterize(input_ptr)
    result = result_ptr.read_string.force_encoding("UTF-8")
    free_string(result_ptr)
    result
  end

  # Convert an array of strings to slugs in a single FFI call.
  def self.slug_batch(strings)
    count = strings.length
    ptr_array = FFI::MemoryPointer.new(:pointer, count)
    str_ptrs = strings.map { |s| FFI::MemoryPointer.from_string(s) }
    ptr_array.write_array_of_pointer(str_ptrs)

    result_ptr = parameterize_batch(ptr_array, count)
    result = result_ptr.read_string.force_encoding("UTF-8")
    free_string(result_ptr)
    result.split("\n")
  end
end
