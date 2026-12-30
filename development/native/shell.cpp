/* Derived from the MIT OpenIHU Display Sample (aaayd).
 * HMI widget lifecycle only. No driver display access or vehicle control. */
#include "view.h"
#include "layout_policy.h"

enum { SHELL_NAMES=5, SHELL_SLOTS=3 };
static const struct { QByteArrayData data[SHELL_NAMES]; char chars[27]; } strings = {
  {
    {-1,5,0,(SHELL_NAMES-0)*16+0},  /* Shell */
    {-1,6,0,(SHELL_NAMES-1)*16+6},  /* onWill */
    {-1,0,0,(SHELL_NAMES-2)*16+13}, /* empty tag */
    {-1,5,0,(SHELL_NAMES-3)*16+14}, /* onDid */
    {-1,6,0,(SHELL_NAMES-4)*16+20}  /* onFull */
  },
  "Shell\0onWill\0\0onDid\0onFull"
};
static const unsigned metadata[] = {
  7,0,0,0,SHELL_SLOTS,14,0,0,0,0,0,0,0,0,
  1,0,29,2,0x0a,
  3,0,30,2,0x0a,
  4,0,31,2,0x0a,
  43,43,43,0
};
static void call_slot(QObject*,QMetaObject::Call,int,void**);
static QMetaObject meta={{0,&strings,metadata,call_slot,0,0}};

struct LateImport { void **slot; const char *name; };
extern "C" LateImport late_IVIExtension[];
/* Collapsed tile presentation, following SPAppstore's noncommercial view/shell.cpp.
 * This only registers a static title and image; game/foreground policy is unchanged.
 * The MSVC ABI passes the three QString value arguments indirectly and the
 * callee destroys them, as in the tested SPAppstore implementation. */
typedef void (*register_fn)(void *,void *,void *,void *,int,unsigned,unsigned,unsigned,int);
static register_fn register_app;
// Optional, system-managed full-screen request; no independent window.
typedef void (*fullscreen_fn)(const QIVIBuiltInSystemUI *);
static fullscreen_fn request_fullscreen;
static wchar_t tile_picture[320];
static void put_text(void *at,const wchar_t *s) {
  new(at) QString(QString::fromWCharArray((const ushort_t *)s,(int)ihu_wcslen(s)));
}
static void describe(QIVIBuiltInSystemUI *ui,bool collapsed) {
  if(!register_app)return;
  void *text[3];
  put_text(&text[0],collapsed?L"Klocki":L"");
  put_text(&text[1],L"");
  put_text(&text[2],collapsed?tile_picture:L"");
  register_app(ui,&text[0],&text[1],&text[2],0,0,0,0,0);
}
static bool load_ivi(){
  HANDLE m=LoadLibraryW(L"IVIExtension.dll");
  if(!m) return false;
  for(LateImport *f=late_IVIExtension;f->slot;f++){
    wchar_t w[200]; int i=0;
    for(;f->name[i] && i<199;i++) w[i]=(wchar_t)f->name[i];
    w[i]=0; *f->slot=GetProcAddressW(m,w);
    if(!*f->slot) return false;
  }
  register_app=(register_fn)GetProcAddressW(m,L"?registerAppDescriptions@QIVIBuiltInSystemUI@@QAAXVQString@@00W4SliderType@1@III_N@Z");
  request_fullscreen=(fullscreen_fn)GetProcAddressW(m,L"?requestFullScreenView@QIVIBuiltInSystemUI@@QBAXXZ");
  if(!request_fullscreen)ihu_log(L"[view] Optional fullscreen API not available");
  wsprintfW(tile_picture,L"%sapp\\tile_icon.png",g_base);
  if(!register_app)ihu_log(L"[view] Optional tile description API not available");
  return true;
}

class Shell: public QObject {
  QQuickView *view;
  QIVIBuiltInSystemUI *ui;
  int timer,described;
  bool loaded,changing,shown,fullscreen_connected;
  void publish(const char *n,int v) {
    QObject *root=reinterpret_cast<QObject *>(view->rootObject());
    if(root) root->setProperty(n,QVariant(v));
  }
  void render(bool permitted) {
    publish("hostForeground",permitted ? 1:0);
    if(!permitted) publish("layoutState",0);
    if(permitted==shown) return;
    shown=permitted;
    if(shown) view->window()->show(); else view->window()->hide();
  }
  void apply(){
    if(!loaded || changing){render(false);return;}
    SystemUI_LayoutInfo l=ui->getWidgetAttribute();
    const int next=l.layoutState==2?1:2;
    if(described!=next){describe(ui,next==1);described=next;}
    SafeRegion r=safe_region(l.x,l.y,l.width,l.height,l.secondaryY,l.layoutState,loaded,changing);
    if(r.visible){
      publish("safeX",r.x); publish("safeY",r.y);
      publish("safeWidth",r.width); publish("safeHeight",r.height);
      publish("layoutState",(int)l.layoutState);
    }
    render(r.visible);
  }
public:
  Shell(QQuickView *v,QIVIBuiltInSystemUI *u):QObject(0),view(v),ui(u),timer(0),described(0),loaded(false),changing(false),shown(false),fullscreen_connected(false){}
  const QMetaObject *metaObject() const override{return &meta;}
  void *qt_metacast(const char *s) override {
    if(s && s[0]=='S' && s[1]=='h' && s[2]=='e' && s[3]=='l' && s[4]=='l' && s[5]==0)return this;
    return QObject::qt_metacast(s);
  }
  int qt_metacall(QMetaObject::Call c,int id,void **a) override {
    id=QObject::qt_metacall(c,id,a); if(id<0)return id;
    if(c==QMetaObject::InvokeMetaMethod){if(id<SHELL_SLOTS)call_slot(this,c,id,a);id-=SHELL_SLOTS;}
    return id;
  }
  void onWill() {
    changing=true; described=0; render(false);
    ui->reportWillSetWidgetStateCompleted(QIVIBuiltInSystemUI::PausingResultNoCapture);
  }
  void onDid() {
    changing=false; apply();
    ui->reportDidSetWidgetStateCompleted(shown ?
      QIVIBuiltInSystemUI::DrawingResultFirstDrawCompleted : QIVIBuiltInSystemUI::DrawingResultNoDraw);
  }
  void onFull() {
    // Re-check the current HMI allocation at the moment of the user request.
    if(!fullscreen_connected || !loaded || changing || !shown) return;
    SystemUI_LayoutInfo l=ui->getWidgetAttribute();
    if(l.layoutState!=3 || !safe_region(l.x,l.y,l.width,l.height,l.secondaryY,l.layoutState,loaded,changing).visible) return;
    ihu_log(L"[view] User requested fullscreen");
    request_fullscreen(ui);
  }
  bool start(){
    QObject *root=reinterpret_cast<QObject *>(view->rootObject());
    if(!root) return false;
    if(request_fullscreen){
      QMetaObject::Connection c=QObject::connect(root,"2fullScreenAsked()",this,"1onFull()",Qt::AutoConnection);
      fullscreen_connected=c.d_ptr!=0;
    }
    publish("fullscreenAvailable",fullscreen_connected ? 1:0);
    loaded=true; timer=startTimer(200,Qt::CoarseTimer);
    if(!timer){loaded=false;return false;}
    apply();return true;
  }
  void timerEvent(QTimerEvent *e) override{if(e->timerId()==timer)apply();}
};
static void call_slot(QObject *o,QMetaObject::Call c,int id,void **){
  if(c!=QMetaObject::InvokeMetaMethod)return;
  Shell *s=static_cast<Shell*>(o);
  if(id==0)s->onWill();else if(id==1)s->onDid();else if(id==2)s->onFull();
}
Shell *shell_start(QQuickView *view){
  if(!load_ivi() || !qobject_meta_import)return 0;
  void *umem=ihu_alloc(1024),*smem=ihu_alloc(sizeof(Shell)+64);
  if(!umem || !smem)return 0;
  QIVIBuiltInSystemUI *ui=new(umem) QIVIBuiltInSystemUI();
  meta.d.superdata=qobject_meta_import;
  Shell *shell=new(smem) Shell(view,ui);
  QMetaObject::Connection a=QObject::connect(ui->object(),"2notifyWillSetWidgetState()",shell,"1onWill()",Qt::AutoConnection);
  QMetaObject::Connection b=QObject::connect(ui->object(),"2notifyDidSetWidgetState()",shell,"1onDid()",Qt::AutoConnection);
  if(!a.d_ptr || !b.d_ptr) return 0;
  SystemUI_StartUpInfo startup=ui->requestGetStartUpInformation();
  ihu_log(L"[view] HMI startup category=%u",startup.appCategory);
  return shell;
}
bool shell_qml_loaded(Shell *shell){return shell && shell->start();}
