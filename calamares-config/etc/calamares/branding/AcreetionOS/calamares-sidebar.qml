/* Sample of QML progress tree.
   SPDX-FileCopyrightText: 2020 Adriaan de Groot <groot@kde.org>
   SPDX-FileCopyrightText: 2021 - 2022 Anke Boersma <demm@kaosx.us>
   SPDX-License-Identifier: GPL-3.0-or-later
   The progress tree (actually a list) is "horizontal" in this example,
   with the steps going to the right.

   Ported to KDE Plasma: uses Kirigami theme colors.
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.3
import QtQuick.Layouts 1.3
import org.kde.kirigami 2.15 as Kirigami

Rectangle {
    id: sideBar;
    color: Kirigami.Theme.backgroundColor
    height: 48;
    width: parent.width

    RowLayout {
        anchors.fill: parent;
        spacing: 2;

        Item {
            Layout.fillHeight: true;
        }

        Repeater {
            model: ViewManager
            Rectangle {
                Layout.leftMargin: 0;
                Layout.fillWidth: true;
                Layout.alignment: Qt.AlignTop;
                height: 42;
                radius: 0;
                color: index == ViewManager.currentStepIndex ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;

                Text {
                    anchors.verticalCenter: parent.verticalCenter;
                    anchors.horizontalCenter: parent.horizontalCenter
                    x: parent.x + 12;
                    color: index == ViewManager.currentStepIndex ? Kirigami.Theme.positiveText : Kirigami.Theme.textColor;
                    text: display;
                    font.pointSize : index == ViewManager.currentStepIndex ? 10 : 9
                }

                Rectangle {
                    height: 2
                    width: 800
                    anchors.bottom: parent.bottom;
                    border.color: ViewManager.currentStepIndex === index ? Kirigami.Theme.positiveText : (ViewManager.currentStepIndex >= index ? Kirigami.Theme.textColor : Kirigami.Theme.highlightedText)
                    border.width: 3

                }
            }
        }
    }
}
