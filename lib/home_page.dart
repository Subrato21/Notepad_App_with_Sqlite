import 'package:flutter/material.dart';
import 'package:notepad_sqlite/data/local/db_helper.dart';

class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //controller
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();

  List<Map<String, dynamic>> allNotes = [];
  DBHelper? dbRef;

  @override
  void initState() {
    super.initState();
    dbRef = DBHelper.getInstance;
    getNotes();
  }

  void getNotes() async {
    allNotes = await dbRef!.getAllNotes();
    setState(() {});
  }

  // the custom bottom sheet
  Widget getBottomSheetWidget({bool isUpdate = false, int sno = 0}) {
    return Container(
      padding: EdgeInsets.all(11),
      width: double.infinity,
      child: Column(
        children: [
          Text(
            isUpdate ? " Update Note Data" : "Add Note",
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 21),
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              hintText: "Enter title here",
              label: Text("Title *"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              // enabledBorder: OutlineInputBorder(
              //   borderRadius: BorderRadius.circular(11),
              // ),
            ),
          ),
          SizedBox(height: 21),
          TextField(
            controller: descController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Enter description here",
              label: Text("Description *"),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
          SizedBox(height: 21),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  // style: OutlinedButton.styleFrom(
                  //   side: BorderSide(
                  //     width: 2,
                  //     color: Colors.black,
                  //   ), // this added for adding a dark border
                  // ),
                  child: Text(isUpdate ? " Update Note" : "Add Note"),
                  onPressed: () async {
                    // here we assign the title controller value to title I mean it is getter
                    var title = titleController.text;
                    var desc = descController.text;
                    if (title.isNotEmpty && desc.isNotEmpty) {
                      bool check = isUpdate
                          ? await dbRef!
                              .updateNote(mTitle: title, mDesc: desc, sno: sno)
                          : await dbRef!.addNote(mTitle: title, mDesc: desc);

                      if (check) {
                        getNotes();
                      }
                      Navigator.pop(context);
                      // pop the button after successfully adding data.
                    }
                  },
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("Cancel"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Notes"),
        centerTitle: true,
      ),
      // all notes viewed here
      body: allNotes.isNotEmpty
          ? ListView.builder(
              itemCount: allNotes.length,
              itemBuilder: (_, index) {
                return ListTile(
                  leading: Text("${index + 1}"),
                  title: Text(allNotes[index][DBHelper.COLUMN_NOTE_TITLE]),
                  subtitle: Text(allNotes[index][DBHelper.COLUMN_NOTE_DESC]),
                  trailing: SizedBox(
                    width: 50,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                builder: (context) {
                                  // here we assign setter to title controller.text
                                  titleController.text = allNotes[index]
                                      [DBHelper.COLUMN_NOTE_TITLE];
                                  descController.text = allNotes[index]
                                      [DBHelper.COLUMN_NOTE_DESC];
                                  return getBottomSheetWidget(
                                      isUpdate: true,
                                      sno: allNotes[index]
                                          [DBHelper.COLUMN_NOTE_SNO]);
                                },
                              );
                            },
                            child: Icon(Icons.edit)),
                        InkWell(
                          onTap: () async {
                            bool check = await dbRef!.deleteNote(
                                sno: allNotes[index][DBHelper.COLUMN_NOTE_SNO]);
                            if (check) {
                              getNotes();
                            }
                          },
                          child: Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          : Center(child: Text("No Notes Yet!!!")),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // notes to be added from here
          showModalBottomSheet(
            context: context,
            builder: (context) {
              // it clear all the data so that when we try to add new not previous data is not showing!
              titleController.clear();
              descController.clear();
              return getBottomSheetWidget();
            },
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
