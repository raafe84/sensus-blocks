#include "../native/layout_policy.h"
#include <cassert>
#include <climits>
#include <cstdio>
int main() {
    auto region=safe_region(0,0,768,1024,0,4,true,false);
    assert(region.visible && region.width==768 && region.height==1024);
    region=safe_region(10,20,500,700,100,3,true,false);
    assert(region.visible && region.x==10 && region.y==100 && region.height==620);
    region=safe_region(10,20,500,700,100,4,true,false);
    assert(region.visible && region.y==20 && region.height==700);
    assert(!safe_region(0,0,768,1024,0,4,false,false).visible);
    assert(!safe_region(0,0,768,1024,0,4,true,true).visible);
    for(int state=-20;state<20;++state)
        if(state!=3 && state!=4)assert(!safe_region(0,0,768,1024,0,state,true,false).visible);
    assert(!safe_region(-1,0,768,1024,0,4,true,false).visible);
    assert(!safe_region(0,-1,768,1024,0,4,true,false).visible);
    assert(!safe_region(768,1024,1,1,0,4,true,false).visible);
    assert(!safe_region(0,0,769,1024,0,4,true,false).visible);
    assert(!safe_region(0,0,768,1025,0,4,true,false).visible);
    assert(!safe_region(0,0,0,1,0,4,true,false).visible);
    assert(!safe_region(0,0,1,0,0,4,true,false).visible);
    assert(!safe_region(INT_MAX,0,1,1,0,4,true,false).visible);
    assert(!safe_region(0,0,INT_MAX,INT_MAX,0,4,true,false).visible);
    assert(!safe_region(INT_MIN,INT_MIN,1,1,0,4,true,false).visible);
    region=safe_region(10,20,500,700,INT_MAX,3,true,false);
    assert(region.visible && region.y==20);
    std::puts("PASS: native HMI bounds/state policy (host CPU, no vehicle API).");
}
