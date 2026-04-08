import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.LocalStorage

Window {
    id: root
    width: 640
    height: 480
    visible: true
    title: "simple list app"
    color: "#1e1e1e"

    property var items: []
    property bool isLoading: true
    property int editingIndex: -1
    property string searchText: ""
    property var filteredItems: []

    function getDB() {
        return LocalStorage.openDatabaseSync("TodoDB", "1.0", "Tasks DB", 10000000);
    }

    Component.onCompleted: {
        let db = getDB();

        db.transaction(function (tx) {
            // tx.executeSql("DROP TABLE IF EXISTS tasks");
            tx.executeSql("CREATE TABLE IF NOT EXISTS tasks (id INTEGER PRIMARY KEY, text TEXT, done INTEGER)");
        });

        loadTasks();
    }

    function saveTasks() {
        let db = getDB();

        db.transaction(function (tx) {
            tx.executeSql("DELETE FROM tasks");

            for (let i = 0; i < items.length; i++) {
                tx.executeSql("INSERT INTO tasks (text, done) VALUES (?, ?)", [items[i].text, items[i].done ? 1 : 0]);
            }
        });

        console.log(JSON.stringify(items));
    }

    function loadTasks() {
        let db = getDB();

        db.transaction(function (tx) {
            let result = tx.executeSql("SELECT * FROM tasks");

            let temp = [];

            for (let i = 0; i < result.rows.length; i++) {
                let row = result.rows.item(i);

                temp.push({
                    text: row.text,
                    done: row.done === 1
                });
            }

            items = temp;

            isLoading = false;
        });
    }

    function filterItems() {
        if (searchText === "") {
            filteredItems = items;
            return;
        }

        let temp = [];

        for (let i = 0; i < items.length; i++) {
            if (items[i].text.toLowerCase().includes(searchText.toLowerCase())) {
                temp.push(items[i]);
            }
        }

        filteredItems = temp;
    }

    onItemsChanged: {
        if (!isLoading) {
            saveTasks();
        }

        filterItems();
    }

    onSearchTextChanged: {
        filterItems();
    }

    // property bool isTick: false

    ColumnLayout {
        anchors.fill: parent
        // anchors.centerIn: parent
        spacing: 10
        // padding: 10

        TextField {
            Layout.fillWidth: true
            placeholderText: "search tasks..."

            background: Rectangle {
                color: "#2c2c2c"
                radius: 6
            }

            color: "white"

            onTextChanged: {
                searchText = text;
            }
        }

        RowLayout {
            spacing: 10

            TextField {
                id: input
                Layout.fillWidth: true
                placeholderText: "enter task"

                background: Rectangle {
                    color: "#2c2c2c"
                    radius: 6
                }

                color: "white"
            }

            Button {
                // id: btn

                background: Rectangle {
                    color: "#4CAF50"
                    radius: 6
                }

                contentItem: Text {
                    text: "Add"
                    color: "white"
                    anchors.centerIn: parent
                }

                onClicked: {
                    if (input.text !== "") {
                        for (let i = 0; i < items.length; i++) {
                            if (items[i].text === input.text) {
                                input.text = "";
                                return;
                            }
                        }

                        items = items.concat([
                            {
                                text: input.text,
                                done: false
                            }
                        ]);

                        // saveTasks();

                        input.text = "";
                    }
                }
            }
        }

        ListView {
            // id: listView
            model: filteredItems
            // anchors.fill: parent
            Layout.fillWidth: true
            Layout.fillHeight: true

            Text {
                visible: filteredItems.length === 0
                text: "no results found"
                color: "gray"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            delegate: Rectangle {
                width: parent.width
                height: 50
                radius: 8
                color: "#2c2c2c"

                Row {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    Button {
                        width: 20
                        height: 20

                        text: modelData.done ? "✓" : ""

                        onClicked: {
                            let temp = items.slice();
                            temp[index].done = !temp[index].done;
                            items = temp;

                            // Qt.callLater(ListView.view.saveTasks);

                        }
                    }

                    Item {
                        width: 200
                        height: parent.height

                        Text {
                            visible: root.editingIndex !== index
                            text: (index + 1) + ". " + modelData.text
                            color: modelData.done ? "#888888" : "white"
                            font.strikeout: modelData.done
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        TextField {
                            id: editField
                            visible: root.editingIndex === index
                            text: modelData.text
                            anchors.verticalCenter: parent.verticalCenter
                            width: 200

                            onEditingFinished: {
                                root.editingIndex = -1;

                                let temp = items.slice();
                                temp[index].text = text;
                                items = temp;
                            }
                        }
                    }

                    Rectangle {
                        width: 60
                        height: 30
                        radius: 5
                        color: "#e53935"

                        Text {
                            text: "Delete"
                            anchors.centerIn: parent
                            color: "white"
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                let temp = items.slice();
                                temp.splice(index, 1);
                                items = temp;

                                // Qt.callLater(ListView.view.saveTasks);
                            }
                        }
                    }

                    Rectangle {
                        width: 60
                        height: 30
                        radius: 5
                        color: "#2196F3"

                        Text {
                            text: "Edit"
                            anchors.centerIn: parent
                            color: "white"
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.editingIndex = index;
                            }
                        }
                    }
                }
            }
        }

        Button {
            // anchors.bottom: 20
            // Layout.fillWidth: true

            // text: "Clear All"

            background: Rectangle {
                color: "#ff9800"
                radius: 6
            }

            contentItem: Text {
                text: "Clear All"
                color: "white"
                anchors.centerIn: parent
            }

            onClicked: {
                items = [];

                // saveTasks();
            }
        }
    }
}
