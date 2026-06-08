import json
import requests
import os

class Redmine:
    def __init__(self, logger):
        self.logger = logger
        self.proxies = {
            "https": os.environ.get("REDMINE_PROXY", "vpce-0974f7457e940e4bf-0s4t8nsz.vpce-svc-0ffc3575422275d21.eu-central-1.vpce.amazonaws.com:8081")
        }
        self.key = os.environ.get("REDMINE_API_KEY")
        self.base_url = os.environ.get("REDMINE_BASE_URL", "https://redmine.iaprobotics-dev.vodafone.com")
    
    def get_status_obj_by_name(self, status_name):
        query = {
            "key": self.key
        }
        status_obj = {}
        try:
            response = requests.get(f"{self.base_url}/issue_statuses.json", params=query, proxies=self.proxies, verify=False);
            self.logger.info("Issue Statuses Retrieved")
            issue_statuses = response.json()['issue_statuses']
            for status in issue_statuses:
                if(status['name'].lower() == status_name.lower()):
                    self.logger.info(f"Status with name: {status_name} found")
                    status_obj = status
                    break
            
            return status_obj
        except requests.exceptions.RequestException as e:
            self.logger.exception("Error Occurred")
            self.logger.exception(e)
            raise e
        except Exception as e:
            self.logger.exception(f"Error {e.__class__} Occurred")
            raise e
    
    def get_issues_by_status_id(self,status_id):
        query = {
            "key": self.key,
            "status_id": status_id
        }
        try:
            self.logger.info("Retrieving Issues")
            response = requests.get(f"{self.base_url}/issues.json", params=query, proxies=self.proxies, verify=False);
            self.logger.info("Issues Retrieved")
            self.logger.info(f"Count of new issues: {len(response.json()['issues'])} ")
            return response.json()
        except requests.exceptions.RequestException as e:
            self.logger.exception("Error Occurred")
            self.logger.exception(e)
            raise e
        except Exception as e:
            self.logger.exception(f"Error {e.__class__} Occurred")
            raise e
            
    def get_issues_by_tracker_id(self,tracker_id):
        query = {
            "key": self.key,
            "tracker_id": tracker_id
        }
        try:
            self.logger.info("Retrieving Issues")
            response = requests.get(f"{self.base_url}/issues.json", params=query, proxies=self.proxies, verify=False);
            self.logger.info("Issues Retrieved")
            self.logger.info(f"Count of new issues: {len(response.json()['issues'])} ")
            return response.json()
        except requests.exceptions.RequestException as e:
            self.logger.exception("Error Occurred")
            self.logger.exception(e)
            raise e
        except Exception as e:
            self.logger.exception(f"Error {e.__class__} Occurred")
            raise e
    
    def get_custom_fields(self):
        query = {
            "key": self.key
        }
        
        try:
            
            response = requests.get(f"{self.base_url}/custom_fields.json", params=query, proxies=self.proxies, verify=False);
            self.logger.info("Custom Fields Retrieved")
            self.logger.info(f'get_custom_fields response: {response.json()}')
            return response.json()
        except requests.exceptions.RequestException as e:
            self.logger.exception("Error Occurred")
            self.logger.exception(e)
            raise e
        except Exception as e:
            self.logger.exception(f"Error {e.__class__} Occurred")
            raise e
            
    def set_issue_status(self, issue_id, status):
        query = {
            "key": self.key,
            
        }
        print(status)
        data = {
            "issue": {
                "status_id": status['id']
            }
        }
        
        try:
            print(f"Issue_id {issue_id}")
            response = requests.put(f"{self.base_url}/issues/{issue_id}.json", params=query, json=data, proxies=self.proxies, verify=False);
            print(response.content)
            self.logger.info("Issue Status Updated")
            return response
        except requests.exceptions.RequestException as e:
            self.logger.exception("Error Occurred")
            self.logger.exception(e)
            raise e
        except Exception as e:
            self.logger.exception(f"Error {e.__class__} Occurred")
            raise e