/* Sensus Blocks experimental WinCE7 view. Derived from the MIT OpenIHU
 * Display Sample (aaayd); no display or firmware changes. */
#include "view.h"
#include "args.h"

void operator delete(void *) noexcept {}
void operator delete(void *, unsigned int) noexcept {}
wchar_t g_base[260];

static QString qs(const wchar_t *s) {
  return QString::fromWCharArray((const ushort_t *)s,(int)ihu_wcslen(s));
}
static void on_qt_message(QtMsgType type,const QMessageLogContext &,const QString &text) {
  ihu_log(L"[qt %d] %s",(int)type,(const wchar_t *)text.utf16());
}

extern "C" int ihu_main(void)
{
  static wchar_t dir[260], path[320];
  static prog_args args;
  int n=(int)GetModuleFileNameW(0,dir,260);
  if(n<=0 || n>=260) return 2;
  while(n>0 && dir[n-1]!=L'\\') --n;
  if(!n) return 2;
  dir[n]=0;
  int b=n-1;
  while(b>0 && dir[b-1]!=L'\\') --b;
  for(int i=0;i<b;i++) g_base[i]=dir[i];
  g_base[b]=0;
  args_get(&args);
  /* Never open an independent full-screen window outside QtArbiter. */
  if(args.argc<3) return 3;
  qInstallMessageHandler(on_qt_message);
  void *appmem=ihu_alloc(1024), *viewmem=ihu_alloc(1024);
  if(!appmem || !viewmem) return 4;
  new(appmem) QGuiApplication(args.argc,args.argv,0x050100);
  QQuickView *view=new(viewmem) QQuickView(0);
  view->setResizeMode(QQuickView::SizeRootObjectToView);
  view->window()->resize(768,1024);
  view->quickWindow()->setColor(QColor(Qt::transparent));
  view->quickWindow()->setClearBeforeRendering(true);
  Shell *shell=shell_start(view);
  if(!shell) return 5;
  wsprintfW(path,L"%sqml\\main.qml",dir);
  if(!ihu_file_exists(path)) return 6;
  view->setSource(QUrl::fromLocalFile(qs(path)));
  if(!view->rootObject() || !shell_qml_loaded(shell)) return 7;
  /* The current SDK does not supply a verified parked-state service.
     The QML surface therefore remains LOCKED in this development build. */
  return QGuiApplication::exec();
}
