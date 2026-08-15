export interface User{
    userId? : number;
    firstName : string;
    lastName : string;
    PassWord : string;
    email: string;
    predefinedUserTypeId : number;
    phonenumber : number;
    isdelete : boolean;
    isactive : boolean;
}