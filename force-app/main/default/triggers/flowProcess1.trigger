trigger flowProcess1 on Employee__c (before insert, after insert, after update) {

    Set<Id> parentIds = new Set<Id>();

    for(Employee__c e : Trigger.new){
        if(e.EmployeeParent__c != null){
            parentIds.add(e.EmployeeParent__c);
        }
    }

    Map<Id, Employee__c> parentMap = new Map<Id, Employee__c>([SELECT Id, RecordType.DeveloperName FROM Employee__c WHERE Id IN :parentIds]);

    for(Employee__c ei :Trigger.new){

        Id pa = ei.EmployeeParent__c;

        if(pa != null){
            for(Employee__c existing : [SELECT Id FROM Employee__c WHERE EmployeeParent__c = :pa]){
                ei.EmployeeParent__c.addError('Not valid');
            }

            if(ei.RecordType.DeveloperName == 'DEV'){
                Employee__c parent = parentMap.get(pa);
                if(parent != null && parent.RecordType.DeveloperName =='DEV'){
                    ei.EmployeeParent__c.addError('Not valid relationship');
                }
            }
        }
    }
    if(Trigger.isAfter){
        mainClass.insertMethod(Trigger.new);
    }
}