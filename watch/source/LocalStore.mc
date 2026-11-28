using Toybox.Application as App;

class LocalStore {
    const RELAY_TOKEN = "relayToken";
    const DEVICE_SECRET = "deviceSecret";
    const USER_CODE = "userCode";
    const VERIFICATION_URL = "verificationUrl";
    const TASKS = "tasks";
    const QUEUE = "mutationQueue";
    const LAST_PROJECT = "lastProject";
    const PROJECT_TASKS = "projectTasks";

    function getRelayToken() {
        return App.Storage.getValue(RELAY_TOKEN);
    }

    function setRelayToken(value) {
        App.Storage.setValue(RELAY_TOKEN, value);
    }

    function getDeviceSecret() {
        return App.Storage.getValue(DEVICE_SECRET);
    }

    function setPendingPair(deviceSecret, userCode, verificationUrl) {
        App.Storage.setValue(DEVICE_SECRET, deviceSecret);
        App.Storage.setValue(USER_CODE, userCode);
        App.Storage.setValue(VERIFICATION_URL, verificationUrl);
    }

    function getUserCode() {
        return App.Storage.getValue(USER_CODE);
    }

    function getVerificationUrl() {
        return App.Storage.getValue(VERIFICATION_URL);
    }

    function clearPendingPair() {
        App.Storage.deleteValue(DEVICE_SECRET);
        App.Storage.deleteValue(USER_CODE);
        App.Storage.deleteValue(VERIFICATION_URL);
    }

    function getTasks() {
        var tasks = App.Storage.getValue(TASKS);
        return tasks == null ? [] : tasks;
    }

    function setTasks(tasks) {
        App.Storage.setValue(TASKS, tasks);
    }

    function getQueue() {
        var queue = App.Storage.getValue(QUEUE);
        return queue == null ? [] : queue;
    }

    function setQueue(queue) {
        App.Storage.setValue(QUEUE, queue);
    }

    // The last opened list (e.g. Dagligvarer). The app opens straight into it on launch.
    function getLastProject() {
        var project = App.Storage.getValue(LAST_PROJECT);
        return project instanceof Dictionary && project["id"] instanceof String ? project : null;
    }

    function setLastProject(id, name) {
        App.Storage.setValue(LAST_PROJECT, {"id" => id, "name" => name});
    }

    // One cached project list, so the last list renders instantly before the first sync.
    function getProjectTasks(projectId) {
        var cached = App.Storage.getValue(PROJECT_TASKS);
        if (cached instanceof Dictionary && cached["id"] instanceof String && projectId instanceof String && projectId.equals(cached["id"]) && cached["tasks"] instanceof Array) {
            return cached["tasks"];
        }
        return [];
    }

    function setProjectTasks(projectId, tasks) {
        App.Storage.setValue(PROJECT_TASKS, {"id" => projectId, "tasks" => tasks});
    }

    function unpair() {
        App.Storage.deleteValue(LAST_PROJECT);
        App.Storage.deleteValue(PROJECT_TASKS);
        App.Storage.deleteValue(RELAY_TOKEN);
        App.Storage.deleteValue(TASKS);
        App.Storage.deleteValue(QUEUE);
        clearPendingPair();
    }
}
