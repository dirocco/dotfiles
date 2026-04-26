#pragma once
#include <memory>
#include <stdlib.h>

template<typename T, int poolSize>
class StlStackAllocator
{
public:
    // boilerplate
    typedef T        value_type;
    typedef T*       pointer;
    typedef const T* const_pointer;
    typedef T&       reference;
    typedef const T& const_reference;
    typedef std::size_t    size_type;
    typedef std::ptrdiff_t difference_type;

    template <class U>
    struct rebind {
        typedef StlStackAllocator<U, poolSize> other;
    };

    T* m_backing;
    int* m_stack;
    static constexpr size_t PoolSize = poolSize;

    int pos = 0;

    StlStackAllocator()
    {
        m_backing = (T*)aligned_alloc(64, poolSize * sizeof(T));
        m_stack = (int*)aligned_alloc(64, poolSize * sizeof(int));

        for(int i = poolSize - 1; i >= 0; --i)
            m_stack[i] = i;
        pos = poolSize - 1;
    }

    ~StlStackAllocator()
    {
        free(m_backing);
        free(m_stack);
    }

    StlStackAllocator(StlStackAllocator&) = delete;
    StlStackAllocator(const StlStackAllocator&) = delete;
#if 0
    template <class U>
    StlStackAllocator(const StlStackAllocator<U, poolSize>& a) {
        m_backing = (T*)a.m_backing;
        m_stack = (T**)a.m_stack;
        pos = a.pos;
        //throw std::bad_alloc();
    }
    //template< class U > StlStackAllocator( const StlStackAllocator<U, poolSize >& other ) {}
#endif

    T* allocate(size_t n, const void*) { return allocate(n); }
    T* allocate(size_t n)
    {
        if(pos < 0) [[unlikely]]
        {
            //err("StlStackAllocator ran out of memory!\n");
            return (T*)malloc(sizeof(T));
        }
        T* t = m_backing + m_stack[pos--];
        return t;
    }

    void deallocate(T* p, size_t)
    {
        if(p < m_backing || p > &m_backing[poolSize]) [[unlikely]]
        {
            // allocation came from outside of pool
            free(p);
            return;
        }

        m_stack[++pos] = p - m_backing;
    }
};

template<typename T, size_t Size>
struct StlStackAllocatorThreadLocal
{
    // boilerplate
    typedef T        value_type;
    typedef T*       pointer;
    typedef const T* const_pointer;
    typedef T&       reference;
    typedef const T& const_reference;
    typedef std::size_t    size_type;
    typedef std::ptrdiff_t difference_type;

    template <class U>
        struct rebind {
            typedef StlStackAllocatorThreadLocal<U, Size> other;
        };

    typedef StlStackAllocator<T, Size> Allocator;

    static Allocator& m_allocator()
    {
        static thread_local Allocator a;
        return a;
    }

    T* allocate(size_t n)
    {
        return m_allocator().allocate(n);
    }

    void deallocate(T* p, size_t n)
    {
        m_allocator().deallocate(p, n);
    }
};

