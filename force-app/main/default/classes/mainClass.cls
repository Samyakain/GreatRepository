global class mainClass {

    public static Boolean isRunning = false;

    public class Result {
        Decimal maxBA = 0;
        Decimal maxDEV = 0;
        Decimal sumBA = 0;
        Decimal sumDEV = 0;
    }

    global static void insertMethod(List<Employee__c> eList){

        //recursion
        if(isRunning){
            return;
        }
        isRunning = true;

        List<Employee__c> allRecords = [SELECT Id, EmployeeParent__c, BA_Score__c, DEV_score__c, MAX_BA_score__c, MAX_DEV_score__c, SUM_BA_score__c, SUM_DEV_score__c, RecordType.DeveloperName FROM Employee__c];

        Map<Id, List<Employee__c>> parentChildMap = new Map<Id, List<Employee__c>>();

        for(Employee__c e : allRecords){
            if(e.EmployeeParent__c != null){
                if(!parentChildMap.containsKey(e.EmployeeParent__c)){
                    parentChildMap.put(e.EmployeeParent__c, new List<Employee__c>());
                }
                parentChildMap.get(e.EmployeeParent__c).add(e);
            }
        }

        List<Employee__c> updateList = new List<Employee__c>();
        for(Employee__c e : allRecords){
            Result res = calculate(e, parentChildMap);
            Employee__c upd = new Employee__c();
            upd.Id = e.Id;
            upd.MAX_BA_score__c  = res.maxBA;
            upd.MAX_DEV_score__c = res.maxDEV;
            upd.SUM_BA_score__c  = res.sumBA;
            upd.SUM_DEV_score__c = res.sumDEV;
            updateList.add(upd);
        }

        if(!updateList.isEmpty()){
            update updateList;
        }
        isRunning = false;
    }

    public static Result calculate(Employee__c node, Map<Id, List<Employee__c>> parentChildMap){
        Result res = new Result();
        if(!parentChildMap.containsKey(node.Id)){
            return res;
        }
        for(Employee__c child : parentChildMap.get(node.Id)){
            Result childRes = calculate(child, parentChildMap);
            if(child.RecordType.DeveloperName == 'BA'){
                Decimal score = (child.BA_Score__c == null ? 0 : child.BA_Score__c);
                res.sumBA += childRes.sumBA + score;
                res.maxBA = Math.max(res.maxBA, childRes.maxBA + score);
            }
            if(child.RecordType.DeveloperName == 'DEV'){
                Decimal score = (child.DEV_score__c == null ? 0 : child.DEV_score__c);
                res.sumDEV += childRes.sumDEV + score;
                res.maxDEV = Math.max(res.maxDEV, childRes.maxDEV + score);
            }
        }
        return res;
    }
}