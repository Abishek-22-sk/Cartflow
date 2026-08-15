import { Component } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { User } from '../../model/user';
import { CommonService } from '../../Service/CommonService';

@Component({
  selector: 'app-create-user',
  imports: [FormsModule],
  templateUrl: './create-user.html',
  styleUrl: './create-user.css',
})
export class CreateUser {
  user : User ={
    firstName : "", 
    lastName :"", 
    PassWord : "",
    email : "", 
    phonenumber : 0,
    predefinedUserTypeId : 0,
    isactive : true,
    isdelete : false,
  };
  successMessage = '';
  errorMessage ='';

  constructor(private commonService : CommonService){}

onSub(){
  this.commonService.createUser(this.user).subscribe({
    next:(res) =>{
      this.successMessage = 'user create successfully';
      this.errorMessage = '';
      console.log('created',res);
    },
      error: (err) => {
        this.errorMessage = 'Failed to create user.';
        this.successMessage = '';
        console.error('Error:', err);
      }
  })
  }
}


