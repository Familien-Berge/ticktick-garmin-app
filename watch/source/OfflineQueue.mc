class OfflineQueue {
    // Raised from 8: a shopping trip checks off many items, often out of phone range.
    const MAX_MUTATIONS = 30;
    var store;

    function initialize(localStore) {
        store = localStore;
    }

    function size() {
        return store.getQueue().size();
    }

    function enqueueComplete(task, mutationId) {
        var queue = store.getQueue();
        if (queue.size() >= MAX_MUTATIONS) {
            return false;
        }
        queue.add({
            "type" => "complete",
            "taskId" => task["id"],
            "projectId" => task["projectId"],
            "mutationId" => mutationId
        });
        store.setQueue(queue);
        return true;
    }

    function head() {
        var queue = store.getQueue();
        return queue.size() == 0 ? null : queue[0];
    }

    function removeHead() {
        var queue = store.getQueue();
        if (queue.size() > 0) {
            queue.remove(queue[0]);
            store.setQueue(queue);
        }
    }

    function tail() {
        var queue = store.getQueue();
        return queue.size() == 0 ? null : queue[queue.size() - 1];
    }

    // Removes a not-yet-sent mutation (used by undo). Returns true when it was still queued.
    function removeById(mutationId) {
        var queue = store.getQueue();
        for (var index = queue.size() - 1; index >= 0; index -= 1) {
            var queuedId = queue[index]["mutationId"];
            if (queuedId instanceof String && queuedId.equals(mutationId)) {
                queue.remove(queue[index]);
                store.setQueue(queue);
                return true;
            }
        }
        return false;
    }

    function containsTask(taskId) {
        if (!(taskId instanceof String)) {
            return false;
        }
        var queue = store.getQueue();
        for (var index = 0; index < queue.size(); index += 1) {
            var queuedTask = queue[index]["taskId"];
            if (queuedTask instanceof String && queuedTask.equals(taskId)) {
                return true;
            }
        }
        return false;
    }
}
