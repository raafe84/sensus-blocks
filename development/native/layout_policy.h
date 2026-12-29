// Pure, platform-independent policy for the HMI-allocated application area.
// The layout policy only decides foreground visibility, not safety permission.
#pragma once
struct SafeRegion { int x,y,width,height; bool visible; };
inline SafeRegion safe_region(int x,int y,int width,int height,int secondaryY,
                             int layoutState,bool loaded,bool transitioning) {
    SafeRegion out={0,0,0,0,false};
    if(!loaded || transitioning || (layoutState!=3 && layoutState!=4))return out;
    // Validate before subtracting or adding to avoid integer overflow.
    if(x<0 || y<0 || x>768 || y>1024 || width<=0 || height<=0 ||
       width>768-x || height>1024-y)return out;
    int top=y;
    if(layoutState==3 && secondaryY>y && secondaryY<y+height)top=secondaryY;
    out.x=x;out.y=top;out.width=width;out.height=y+height-top;out.visible=true;
    return out;
}
