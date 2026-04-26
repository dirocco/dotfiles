catch syscall 60
catch syscall 231

set debuginfod enabled on

#add-auto-load-safe-path /opt/gcc-11/lib64/libstdc++.so.6.0.29-gdb.py

#python
#import sys
#sys.path.insert(0, '/usr/share/gcc-9/python/')
#from libstdcxx.v6.printers import register_libstdcxx_printers
#register_libstdcxx_printers (None)
#end

enable pretty-printer

define rr
    python gdb.execute("file " + gdb.current_progspace().filename)
# clear cache
    directory
    run
end

set scheduler-locking step
