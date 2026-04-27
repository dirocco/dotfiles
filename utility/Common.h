#pragma once

#include "FixedPoint.h"
#include "ToTuple.h"

#include <format>
#include <cstdint>
#include <time.h>
#include <assert.h>

constexpr bool Simulation = true;

using Timestamp = int64_t; // time in nanoseconds since 1970
namespace Time
{
    static inline Timestamp SimTime = 0;
    static inline Timestamp now()
    {
        return SimTime;
    }

    // 1 second conversions
    static constexpr Timestamp nanosecond = 1000000000;
    static constexpr Timestamp microsecond = nanosecond / 1000;
    static constexpr Timestamp millisecond = microsecond / 1000;
    static constexpr Timestamp second = 1;
    static constexpr Timestamp minute = 60;
    static constexpr Timestamp hour = 60 * minute;
    static constexpr Timestamp day = 24 * hour;

    static inline Timestamp realtime()
    {
        struct timespec ts;
        clock_gettime(CLOCK_MONOTONIC, &ts);

        return ts.tv_sec * nanosecond + ts.tv_nsec;
    }

    static inline Timestamp MidnightTimeNYC;

    void setMidnightTimeNYC(Timestamp curTime)
    {
        std::chrono::nanoseconds chronoTime(curTime);
        std::chrono::time_point<std::chrono::system_clock, std::chrono::nanoseconds> chronoEpochTime(chronoTime);

        auto utc_now = std::chrono::floor<std::chrono::seconds>(chronoEpochTime);
        auto local = std::chrono::zoned_time{"America/New_York", utc_now};
        local = std::chrono::floor<std::chrono::days>(local.get_local_time());
        auto systp = local.get_sys_time();
        MidnightTimeNYC = std::chrono::duration_cast<std::chrono::nanoseconds>(systp.time_since_epoch()).count();

        fprintf(stderr, "Set midnightTimeNYC to %lu\n", MidnightTimeNYC);
    }
}

struct Packet
{
    uint16_t len;
    Timestamp recvTime;
    const unsigned char* data;
};

template<typename T>
T bswap(T n)
{
    if constexpr(std::is_integral_v<T> && sizeof(T) > 1)
    {
        if constexpr(sizeof(T) == 2)
            return __builtin_bswap16(n);
        else if constexpr(sizeof(T) == 4)
            return __builtin_bswap32(n);
        return __builtin_bswap64(n);
    }
    else return n;
}

template<size_t len>
struct Symbol
{
    char s[len];
};

template<size_t N>
struct std::formatter<Symbol<N>> : std::formatter<std::string> {
    constexpr auto parse(std::format_parse_context& ctx) {
        return ctx.begin(); // no custom format specs
    }

    auto format(const Symbol<N>& s, format_context& ctx) const {
        return std::format_to(ctx.out(), "{}", std::string_view(s.s, N));
    }
};

enum class Side : int8_t
{
    Bid = 1,
    Ask = -1,
};

using Price = FixedPoint<int64_t, 10000>;
using Quantity = FixedPoint<uint32_t, 0>;

enum class MessageKind : int8_t
{
    UNKNOWN = 0,
    ADD = 1,
    MODIFY,
    DELETE,
    EXECUTE = 4,
    TRADE,
    MARKET_STATUS,
    IMBALANCE,
    AUCTION,
    SYSTEM,
};

template<typename... Args>
void fatal_assert(bool condition, std::format_string<Args...> fmt, Args&&... args)
{
    if(condition) [[likely]] return;

    fprintf(stderr, "FATAL: %s\n", std::format(fmt, std::forward<Args>(args)...).c_str());
    asm("int $3");
}


template<typename T>
size_t printStruct(char* buf, size_t len, T&& t)
{
    auto tup = to_tuple<T>(std::forward<decltype(t)>(t));
    size_t pos = 0;
    std::apply([&](auto const&... args)
            {
                (( pos += std::format_to_n(buf + pos, len - pos, "{} ", args).size), ...);
            }, tup);
    buf[pos] = 0;
    return pos;
}

template<typename T>
void printStruct(FILE* file, T&& t)
{
    char buf[1024];
    size_t len = printStruct(buf, sizeof(buf), t);
    fprintf(file, "%.*s\n", (int)len, buf);
}

template<typename T>
size_t printBswapStruct(char* buf, size_t len, T&& t)
{
    auto tup = to_tuple<T>(std::forward<decltype(t)>(t));
    size_t pos = 0;
    std::apply([&](auto const&... args)
            {
                (( pos += std::format_to_n(buf + pos, len - pos, "{} ", bswap(args)).size), ...);
            }, tup);
    buf[pos] = 0;
    return pos;
}

template<typename T>
void printBswapStruct(FILE* file, T&& t)
{
    char buf[1024];
    size_t len = printBswapStruct(buf, sizeof(buf), t);
    fprintf(file, "%.*s\n", (int)len, buf);
}
