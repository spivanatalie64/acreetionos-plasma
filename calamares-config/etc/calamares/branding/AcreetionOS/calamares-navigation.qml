/* Sample of QML navigation.
   SPDX-FileCopyrightText: 2020 Adriaan de Groot <groot@kde.org>
   SPDX-FileCopyrightText: 2021 - 2022 Anke Boersma <demm@kaosx.us>
   SPDX-License-Identifier: GPL-3.0-or-later
   This navigation panel is for a "vertical" layout, with
   mouse areas for next and previous and it includes the logo
   plus About & Debug buttons.

   Ported to KDE Plasma: uses Kirigami components and Plasma theme colors.
*/
import io.calamares.ui 1.0
import io.calamares.core 1.0

import QtQuick 2.3
import QtQuick.Layouts 1.3
import org.kde.kirigami 2.15 as Kirigami

Rectangle {
    id: navigationBar;
    color: Kirigami.Theme.backgroundColor
    height: parent.height;
    width: 64;

    ColumnLayout {
        id: buttonBar
        anchors.fill: parent;
        spacing: 1

        Image {
            Layout.topMargin: 1;
            Layout.bottomMargin: parent.height / 7;
            Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
            id: logo;
            width: 62;
            height: width;  // square
            source: "file:/" + Branding.imagePath(Branding.ProductLogo);
            sourceSize.width: width;
            sourceSize.height: height;
        }

        Rectangle {
            id: backArea
            Layout.fillWidth: true;
            Layout.preferredHeight: parent.height / 7;
            color: mouseBack.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;
            enabled: ViewManager.backEnabled;
            visible: ViewManager.backAndNextVisible;

            MouseArea {
                id: mouseBack
                anchors.fill: parent;
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true

                Text {
                    anchors.centerIn: parent
                    text: qsTr("Back")
                    color: !backArea.enabled ? Kirigami.Theme.backgroundColor : (mouseBack.containsMouse ? Kirigami.Theme.positiveText : Kirigami.Theme.textColor)
                    font.pointSize : 8
                }
                Image {
                    source: "pan-start-symbolic.svg"
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset : 18
                    fillMode: Image.PreserveAspectFit
                    height: 32
                    opacity: backArea.enabled ? 1 : 0.2
                }

                onClicked: { ViewManager.back(); }
            }
        }

        Rectangle {
            id: nextArea
            Layout.preferredHeight: parent.height / 7;
            Layout.fillWidth: true
            color: mouseNext.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;
            enabled: ViewManager.nextEnabled;
            visible: ViewManager.backAndNextVisible;

            MouseArea {
                id: mouseNext
                anchors.fill: parent;
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Next")
                    color: !nextArea.enabled ? Kirigami.Theme.backgroundColor : (mouseNext.containsMouse ? Kirigami.Theme.positiveText : Kirigami.Theme.textColor)
                    font.pointSize : 8
                }
                Image {
                    source: "pan-end-symbolic.svg"
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset : 18
                    fillMode: Image.PreserveAspectFit
                    height: 32
                    opacity: nextArea.enabled ? 1 : 0.2
                }

                onClicked: { ViewManager.next(); }
            }
        }

        Rectangle {
            id: cancelArea
            height: parent.height / 7;
            Layout.fillWidth: true
            color: mouseCancel.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;

             /*
             * The ViewManager has settings -- user-controlled via the
             * branding component, and party based on program state --
             * whether the quit button should be enabled and visible.
             */

             enabled: ViewManager.quitEnabled;
             visible: ViewManager.quitVisible && ( ViewManager.currentStepIndex < ViewManager.rowCount()-1);

            ToolTip {
                width: 59
                visible: mouseCancel.containsMouse
                timeout: 5000
                delay: 1000
                text: ViewManager.quitTooltip;
            }

            MouseArea {
                id: mouseCancel
                anchors.fill: parent;
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Cancel")
                    color: !cancelArea.enabled ? Kirigami.Theme.backgroundColor : (mouseCancel.containsMouse ? Kirigami.Theme.negativeText : Kirigami.Theme.textColor)
                    font.pointSize : 8
                }
                Image {
                    source: "draw-rectangle.svg"
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset : 18
                    fillMode: Image.PreserveAspectFit
                    height: 9
                    opacity: cancelArea.enabled ? 1 : 0.2
                }

                onClicked: { ViewManager.quit(); }
            }
        }

        Item {
            Layout.fillHeight: true;
        }

        Rectangle {
            id: debugArea
            Layout.fillWidth: true;
            height: 35
            Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
            color: mouseAreaDebug.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;
            visible: debug.enabled

            MouseArea {
                id: mouseAreaDebug
                anchors.fill: parent;
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                Text {
                    anchors.centerIn: parent
                    text: qsTr("Debug")
                    color: mouseAreaDebug.containsMouse ? Kirigami.Theme.positiveText : Kirigami.Theme.backgroundColor
                    font.pointSize : 8
                }

                onClicked: debug.toggle()
            }
        }

        Rectangle {
            id: aboutArea
            Layout.fillWidth: true;
            height: 35
            Layout.alignment: Qt.AlignHCenter | Qt.AlignBottom
            color: mouseAreaAbout.containsMouse ? Kirigami.Theme.highlightColor : Kirigami.Theme.backgroundColor;
            visible: true

            MouseArea {
                id: mouseAreaAbout
                anchors.fill: parent;
                cursorShape: Qt.PointingHandCursor
                hoverEnabled: true
                Text {
                    anchors.centerIn: parent
                    text: qsTr("About")
                    ToolTip {
                        visible: mouseAreaAbout.containsMouse
                        delay: 1000
                        text: qsTr("Info about Calamares")
                    }
                    color: mouseAreaAbout.containsMouse ? Kirigami.Theme.positiveText : Kirigami.Theme.highlightedText
                    font.pointSize : 8
                }

                property variant window;
                onClicked: {
                    var component = Qt.createComponent("about.qml");
                    window = component.createObject();
                    window.show();
                }
            }
        }
    }
}
