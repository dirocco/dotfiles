#include "Common.h"
#include "Config.h"

#include <pcap.h>
#include <netinet/ip.h>
#include <arpa/inet.h>

class PcapReader
{
    FILE* file = nullptr;
    pcap_t* handle = nullptr;
    bool finished = false;

    struct pcap_pkthdr header;

    static constexpr uint16_t ETHER_TYPE_IP = 0x0800;
    static constexpr uint16_t ETHER_TYPE_8021Q = 0x8100;

public:
    PcapReader(const std::string& configSection)
    {
        auto filename = GlobalConfig.get<std::string>("nasdaq", "filename");

        char errbuf[PCAP_ERRBUF_SIZE] = {};
        handle = pcap_open_offline_with_tstamp_precision(filename.c_str(), PCAP_TSTAMP_PRECISION_NANO, errbuf);

        fatal_assert(handle, "Unable to open file {}: {}\n", filename, errbuf);


    }

    bool done()
    {
        return finished;
    }

    Packet next()
    {
        Packet packet;

        auto pkt_ptr  = pcap_next(handle,&header);
        if(!pkt_ptr) [[unlikely]]
        {
            finished = true;
            return { .len = 0, .recvTime = 0, .data = nullptr };
        }

        int ether_type = ((int)(pkt_ptr[12]) << 8) | (int)pkt_ptr[13];
        int ether_offset = 0;

        if (ether_type == ETHER_TYPE_IP) //most common
            ether_offset = 14;
        else if (ether_type == ETHER_TYPE_8021Q) //my traces have this
            ether_offset = 18;
        else
            fatal_assert(false, "unrecognized ether_type {}\n", ether_type);

        pkt_ptr += ether_offset;
        struct ip *ip_hdr = (struct ip *)pkt_ptr;
        static constexpr size_t udp_header_len = 8;
        packet.len = ntohs(ip_hdr->ip_len) - (ip_hdr->ip_hl * 4) - udp_header_len;
        packet.data = pkt_ptr + (ip_hdr->ip_hl * 4) + udp_header_len;
        packet.recvTime = header.ts.tv_sec * Time::nanosecond + header.ts.tv_usec;
        return packet;
    }
};
