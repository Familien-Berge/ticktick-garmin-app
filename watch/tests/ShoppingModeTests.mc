import Toybox.Test;
import Toybox.Lang;

// Shopping-list mode: sectioned rows, one-tap check-off, BACK undo, send after the undo window.
function shoppingController() {
    var controller = new TaskController();
    controller.store.unpair();
    controller.store = new PairedTestStore();
    controller.queue = new OfflineQueue(new QueueTestStore());
    controller.relay = new NoopRelay();
    controller.mode = "project";
    controller.projectId = "groceries";
    controller.projectName = "Dagligvarer";
    controller.tasks = [
        {"id" => "eple", "projectId" => "groceries", "title" => "Epler", "section" => "Grønt"},
        {"id" => "agurk", "projectId" => "groceries", "title" => "Agurk", "section" => "Grønt"},
        {"id" => "melk", "projectId" => "groceries", "title" => "Melk", "section" => "Meieri"}
    ];
    controller.selected = 0;
    controller.fixSelection(1);
    return controller;
}

(:test)
function sectionHeadersAreInterleavedAndNeverSelected(logger as Test.Logger) as Boolean {
    var controller = shoppingController();
    var rows = controller.activeItems();
    Test.assertEqual(5, rows.size());
    Test.assert(controller.isHeader(rows[0]));
    Test.assert(controller.isHeader(rows[3]));
    Test.assertEqual(1, controller.selected);
    controller.move(1);
    Test.assertEqual(2, controller.selected);
    controller.move(1);
    Test.assertEqual(4, controller.selected);
    controller.move(1);
    Test.assertEqual(1, controller.selected);
    controller.move(-1);
    Test.assertEqual(4, controller.selected);
    return true;
}

(:test)
function oneTapChecksOffAndQueuesWithoutConfirmation(logger as Test.Logger) as Boolean {
    var controller = shoppingController();
    controller.activate();
    Test.assert(!controller.confirmingCompletion);
    Test.assertEqual(2, controller.tasks.size());
    Test.assertEqual(1, controller.queue.size());
    Test.assert(controller.undoActive());
    Test.assertEqual("checked", controller.status);
    // Nothing is sent while the undo window is open.
    controller.flushQueue();
    Test.assert(controller.relay.lastAction == null);
    return true;
}

(:test)
function backUndoesTheLastCheckOff(logger as Test.Logger) as Boolean {
    var controller = shoppingController();
    controller.checkOffItem(2);
    Test.assertEqual(2, controller.tasks.size());
    Test.assert(controller.goBack());
    Test.assertEqual("project", controller.mode);
    Test.assertEqual(3, controller.tasks.size());
    Test.assertEqual("agurk", controller.tasks[1]["id"]);
    Test.assertEqual(0, controller.queue.size());
    Test.assert(!controller.undoActive());
    return true;
}

(:test)
function queuedItemsStayHiddenAfterRefresh(logger as Test.Logger) as Boolean {
    var controller = shoppingController();
    controller.checkOffItem(1);
    controller.clearUndo();
    controller.busy = true;
    controller.pendingViewMode = "project";
    controller.pendingProjectId = "groceries";
    controller.pendingAppend = false;
    controller.onTasks(200, {"ok" => true, "data" => {"tasks" => [
        {"id" => "eple", "projectId" => "groceries", "title" => "Epler", "section" => "Grønt"},
        {"id" => "agurk", "projectId" => "groceries", "title" => "Agurk", "section" => "Grønt"},
        {"id" => "melk", "projectId" => "groceries", "title" => "Melk", "section" => "Meieri"}
    ]}});
    Test.assertEqual(2, controller.tasks.size());
    Test.assertEqual("agurk", controller.tasks[0]["id"]);
    return true;
}

(:test)
function checkedItemIsSentAfterUndoWindow(logger as Test.Logger) as Boolean {
    var controller = shoppingController();
    controller.checkOffItem(1);
    controller.lastActionMs = -10000;
    controller.onTick();
    Test.assert(!controller.undoActive());
    Test.assertEqual("replay", controller.relay.lastAction);
    return true;
}
