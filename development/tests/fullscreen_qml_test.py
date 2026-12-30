"""Optional desktop Qt smoke test. Does not verify IHU Qt 5.1 or actual vehicle behavior."""
from pathlib import Path
from PySide6.QtCore import QUrl, QPoint, QObject, Qt
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView
from PySide6.QtTest import QTest
app=QGuiApplication([])
view=QQuickView()
view.setSource(QUrl.fromLocalFile(str((Path(__file__).resolve().parents[1] / 'qml/main.qml'))))
assert view.status() == QQuickView.Status.Ready, [x.toString() for x in view.errors()]
view.show()
root=view.rootObject()
button=root.findChild(QObject,'fullscreenButton')
game=root.findChild(QObject,'gameView')
assert button and game
for k,v in {'safeX':10,'safeY':500,'safeWidth':748,'safeHeight':330,'hostForeground':1,'layoutState':3,'fullscreenAvailable':1}.items():
    assert root.setProperty(k,v),k
app.processEvents()
assert button.property('visible')
assert not game.property('visible') # real app lacks a verified parked-state provider
asked=[]
root.fullScreenAsked.connect(lambda: asked.append('request'))
# Tap directly within the button's allocated region.
from PySide6.QtCore import QPointF
p=button.mapToScene(QPointF(button.width()/2,button.height()/2))
QTest.mouseClick(view,Qt.MouseButton.LeftButton,Qt.KeyboardModifier.NoModifier,QPoint(round(p.x()),round(p.y())))
app.processEvents()
assert asked==['request'],asked
root.setProperty('layoutState',4)
root.setProperty('safeY',56)
root.setProperty('safeHeight',856)
app.processEvents()
assert not button.property('visible')
assert not game.property('visible')
root.setProperty('layoutState',3)
root.setProperty('fullscreenAvailable',0)
app.processEvents()
assert not button.property('visible')
root.setProperty('fullscreenAvailable',1)
root.setProperty('hostForeground',0)
app.processEvents()
assert not button.property('visible')
print('PASS offscreen Qt 6: button click emits one request, hidden in fullscreen/background/unsupported; gameplay stays locked.')
