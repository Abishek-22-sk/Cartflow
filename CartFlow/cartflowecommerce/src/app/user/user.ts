import { NgIf } from "@angular/common";
import { Component, inject, OnInit } from "@angular/core";
import { UserService } from "./UserService";
import { UserModel } from "../models/user.model";



@Component({
  selector: 'app-user',
  imports: [NgIf],
  templateUrl: './user.html',
  styleUrl: './user.css',
})

export class UserComponent implements OnInit {
  private userService = inject(UserService);
  user: UserModel | null = null;
loading: any;

  ngOnInit() {
    // Runs when page loads → fetches user with ID 1
    this.userService.getUserById(1).subscribe({
      next: (data) => this.user = data,
      error: (err) => console.error(err)
    });
  }

}
